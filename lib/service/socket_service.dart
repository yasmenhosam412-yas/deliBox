import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/network/dio_client.dart';
import '../core/network/socket_config.dart';
import '../features/orders/models/order_status.dart';
import 'local_notification_service.dart';

/// A notification / order update received from the server.
class AppNotification {
  final String id;
  final String title;
  final String body;
  final int? orderId;

  /// Raw order status when the update carries one (e.g. `preparing`).
  final String? status;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.orderId,
    this.status,
  });

  /// Builds a notification from a payload map. Handles both flat payloads and
  /// Laravel's `{id, type, data: {...}}` shape. Returns null when the payload
  /// has nothing displayable.
  static AppNotification? fromPayload(dynamic raw, {String? fallbackId}) {
    var payload = raw;
    if (payload is String) {
      try {
        payload = jsonDecode(payload);
      } catch (_) {
        return null;
      }
    }
    if (payload is! Map) return null;

    final map = Map<String, dynamic>.from(payload);
    final inner = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : (map['data'] is String ? _tryDecodeMap(map['data']) : null);

    dynamic pick(List<String> keys) {
      for (final source in [inner, map]) {
        if (source == null) continue;
        for (final key in keys) {
          final v = source[key];
          if (v != null && v.toString().isNotEmpty) return v;
        }
      }
      return null;
    }

    final order = pick(['order']);
    final orderMap = order is Map ? order : null;

    final orderIdRaw = pick(['order_id', 'orderId']) ?? orderMap?['id'];
    final orderId = orderIdRaw is num
        ? orderIdRaw.toInt()
        : int.tryParse(orderIdRaw?.toString() ?? '');

    final status = (pick(['status', 'order_status', 'new_status']) ??
            orderMap?['status'])
        ?.toString();

    var title = pick(['title'])?.toString();
    var body = pick(['body', 'message', 'content', 'description'])?.toString();

    if ((title == null || title.isEmpty) &&
        (body == null || body.isEmpty) &&
        status == null) {
      return null;
    }

    if (status != null) {
      final label = OrderStatus.parse(status).label;
      title ??= 'تحديث حالة الطلب';
      body ??= orderId != null ? 'طلبك رقم #$orderId: $label' : label;
    }

    final id = (map['id'] ?? inner?['id'] ?? fallbackId)?.toString();

    return AppNotification(
      id: id ?? '${DateTime.now().microsecondsSinceEpoch}',
      title: title ?? 'DeliBox',
      body: body ?? '',
      orderId: orderId,
      status: status,
    );
  }

  static Map<String, dynamic>? _tryDecodeMap(String source) {
    try {
      final decoded = jsonDecode(source);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }
}

/// Real-time notifications for the signed-in user.
///
/// * Speaks the Pusher protocol (Laravel Reverb) directly over a WebSocket,
///   authorises the user's private channel and shows each event as a system
///   notification on the device.
/// * Reconnects automatically (backoff + on app resume).
/// * If the socket isn't configured or is down, falls back to polling
///   `GET /notifications` so updates still arrive while the app is open.
class NotificationSocketService with WidgetsBindingObserver {
  static final NotificationSocketService _instance =
      NotificationSocketService._internal();
  factory NotificationSocketService() => _instance;
  NotificationSocketService._internal();

  final StreamController<AppNotification> _controller =
      StreamController<AppNotification>.broadcast();

  /// Every notification received (also fired for ones shown on the device),
  /// so screens can refresh themselves.
  Stream<AppNotification> get events => _controller.stream;

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  Timer? _pollTimer;

  bool _started = false;
  bool _connected = false;
  bool _connecting = false;
  bool _observing = false;
  int _retry = 0;
  int? _userId;
  DateTime _lastMessage = DateTime.now();
  Duration _activityTimeout = const Duration(seconds: 30);

  final Set<String> _seenIds = {};
  bool _pollSeeded = false;

  static const Duration _pollInterval = Duration(seconds: 30);

  bool get isConnected => _connected;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Starts notifications for the current user (needs a saved auth token).
  /// Safe to call more than once.
  Future<void> initNotificationSocket() async {
    if (_started) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null || token.isEmpty) {
      _log('⚠️ No auth token yet, notifications not started');
      return;
    }

    _started = true;
    _userId = prefs.getInt('user_id') ?? await _fetchAndStoreUserId(prefs);

    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }

    await LocalNotificationService().init();
    await LocalNotificationService().requestPermission();

    _startPolling();

    if (!SocketConfig.isConfigured) {
      _log(
        '⚠️ REVERB_APP_KEY is not set (use --dart-define=REVERB_APP_KEY=...). '
        'Using polling only.',
      );
      return;
    }
    if (_userId == null) {
      _log('⚠️ Unknown user id, realtime channel not started. Using polling.');
      return;
    }

    await _connect();
  }

  /// Stops everything (call on logout).
  Future<void> disconnect() async {
    _started = false;
    _reconnectTimer?.cancel();
    _heartbeatTimer?.cancel();
    _pollTimer?.cancel();
    _pollTimer = null;
    _pollSeeded = false;
    _seenIds.clear();
    _retry = 0;
    _userId = null;
    await _closeChannel();
    if (_observing) {
      WidgetsBinding.instance.removeObserver(this);
      _observing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _started &&
        !_connected &&
        SocketConfig.isConfigured &&
        _userId != null) {
      _retry = 0;
      _connect();
    }
  }

  // ---------------------------------------------------------------------------
  // WebSocket (Pusher protocol)
  // ---------------------------------------------------------------------------

  Future<void> _connect() async {
    if (_connecting || _connected || !_started) return;
    _connecting = true;
    _reconnectTimer?.cancel();

    try {
      await _closeChannel();

      final channel = WebSocketChannel.connect(SocketConfig.socketUri);
      _channel = channel;
      await channel.ready;

      _lastMessage = DateTime.now();
      _subscription = channel.stream.listen(
        _onMessage,
        onError: (Object e) {
          _log('❌ Socket error: $e');
          _handleDisconnect();
        },
        onDone: _handleDisconnect,
        cancelOnError: true,
      );
    } catch (e) {
      _log('❌ Socket connection failed: $e');
      _connecting = false;
      _scheduleReconnect();
      return;
    }
    _connecting = false;
  }

  Future<void> _closeChannel() async {
    _heartbeatTimer?.cancel();
    _connected = false;
    final sub = _subscription;
    final channel = _channel;
    _subscription = null;
    _channel = null;
    await sub?.cancel();
    try {
      await channel?.sink.close();
    } catch (_) {}
  }

  void _handleDisconnect() {
    if (!_started) return;
    _connected = false;
    _heartbeatTimer?.cancel();
    _subscription = null;
    _channel = null;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (!_started || !SocketConfig.isConfigured) return;
    _reconnectTimer?.cancel();
    final seconds = [1, 2, 5, 10, 20, 30][_retry.clamp(0, 5)];
    _retry++;
    _reconnectTimer = Timer(Duration(seconds: seconds), _connect);
  }

  void _send(String event, Map<String, dynamic> data) {
    try {
      _channel?.sink.add(jsonEncode({'event': event, 'data': data}));
    } catch (e) {
      _log('❌ Socket send error: $e');
    }
  }

  void _onMessage(dynamic message) {
    _lastMessage = DateTime.now();

    Map<String, dynamic> frame;
    try {
      frame = Map<String, dynamic>.from(jsonDecode(message as String) as Map);
    } catch (_) {
      return;
    }

    final event = frame['event']?.toString() ?? '';
    final data = frame['data'];

    switch (event) {
      case 'pusher:connection_established':
        final info = _asMap(data);
        final timeout = info?['activity_timeout'];
        if (timeout is num && timeout > 0) {
          _activityTimeout = Duration(seconds: timeout.toInt());
        }
        _startHeartbeat();
        _subscribeToUserChannel(info?['socket_id']?.toString());
        break;

      case 'pusher:ping':
        _send('pusher:pong', {});
        break;

      case 'pusher:error':
        _log('❌ Pusher error: $data');
        break;

      case 'pusher_internal:subscription_succeeded':
        _connected = true;
        _retry = 0;
        _log('✅ Subscribed to notifications channel');
        break;

      default:
        if (event.startsWith('pusher:') || event.startsWith('pusher_internal:')) {
          return;
        }
        _log('📥 $event: $data');
        _handleIncoming(
          AppNotification.fromPayload(data),
        );
    }
  }

  Future<void> _subscribeToUserChannel(String? socketId) async {
    if (socketId == null || _userId == null) return;
    final channelName = 'private-App.Models.User.$_userId';

    try {
      final response = await DioClient().dio.post(
        SocketConfig.authUrl,
        data: {'socket_id': socketId, 'channel_name': channelName},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final auth = response.data is Map ? response.data['auth'] : null;
      if (auth == null) {
        _log('❌ Channel authorisation returned no auth signature');
        return;
      }
      _send('pusher:subscribe', {'auth': auth, 'channel': channelName});
    } catch (e) {
      _log('❌ Channel authorisation failed: $e');
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(_activityTimeout, (_) {
      if (DateTime.now().difference(_lastMessage) > _activityTimeout * 2) {
        _log('⚠️ Socket went silent, reconnecting');
        _closeChannel().then((_) => _handleDisconnect());
      } else {
        _send('pusher:ping', {});
      }
    });
  }

  Map<String, dynamic>? _asMap(dynamic data) {
    try {
      final decoded = data is String ? jsonDecode(data) : data;
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Polling fallback (GET /notifications)
  // ---------------------------------------------------------------------------

  void _startPolling() {
    _pollTimer?.cancel();
    _poll();
    _pollTimer = Timer.periodic(_pollInterval, (_) => _poll());
  }

  Future<void> _poll() async {
    // While the socket is healthy it delivers everything in real time.
    if (_connected) return;

    try {
      final response = await DioClient().dio.get('/notifications');
      var data = response.data;
      for (var i = 0; i < 3 && data is Map; i++) {
        data = data['data'] ?? data['notifications'] ?? data;
        if (data is List) break;
      }
      if (data is! List) return;

      final fresh = <AppNotification>[];
      for (final item in data.whereType<Map>()) {
        final map = Map<String, dynamic>.from(item);
        final unread = map['read_at'] == null && map['is_read'] != true;
        final notification = AppNotification.fromPayload(map);
        if (notification == null || !_seenIds.add(notification.id)) continue;
        if (unread) fresh.add(notification);
      }

      // The first poll only records what already exists, so opening the app
      // doesn't replay the whole backlog as new notifications.
      if (!_pollSeeded) {
        _pollSeeded = true;
        return;
      }
      for (final notification in fresh) {
        _handleIncoming(notification, dedupe: false);
      }
    } catch (e) {
      _log('❌ Notification poll failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Delivery
  // ---------------------------------------------------------------------------

  void _handleIncoming(AppNotification? notification, {bool dedupe = true}) {
    if (notification == null) return;
    if (dedupe && !_seenIds.add(notification.id)) return;

    if (!_controller.isClosed) _controller.add(notification);

    LocalNotificationService().show(
      id: notification.id.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      orderId: notification.orderId,
    );
  }

  Future<int?> _fetchAndStoreUserId(SharedPreferences prefs) async {
    try {
      final response = await DioClient().dio.get('/profile');
      var data = response.data;
      if (data is Map && data['data'] is Map) data = data['data'];
      final raw = data is Map ? data['id'] : null;
      final id = raw is num ? raw.toInt() : int.tryParse(raw?.toString() ?? '');
      if (id != null) await prefs.setInt('user_id', id);
      return id;
    } catch (e) {
      _log('❌ Could not fetch user id: $e');
      return null;
    }
  }

  void _log(String message) {
    if (kDebugMode) print(message);
  }
}
