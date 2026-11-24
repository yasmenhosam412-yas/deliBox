import 'dart:async';
import 'dart:convert';

import 'package:dart_pusher_channels/dart_pusher_channels.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/network/dio_client.dart';
import '../core/network/socket_config.dart';
import '../features/orders/models/order_status.dart';
import 'local_notification_service.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final int? orderId;
  final String? status;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.orderId,
    this.status,
  });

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
        : null;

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
    final status =
        (pick(['status', 'order_status', 'new_status']) ?? orderMap?['status'])
            ?.toString();

    var title = pick(['title'])?.toString();
    var body = pick(['body', 'message', 'content'])?.toString();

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

    return AppNotification(
      id: (map['id'] ?? fallbackId ?? DateTime.now().microsecondsSinceEpoch)
          .toString(),
      title: title ?? 'DeliBox',
      body: body ?? '',
      orderId: orderId,
      status: status,
    );
  }
}

class _HeaderWebSocketConnection implements PusherChannelsConnection {
  _HeaderWebSocketConnection({
    required this.uri,
    required this.headers,
  });

  final Uri uri;
  final Map<String, dynamic> headers;

  bool _isClosed = false;
  WebSocketChannel? _channel;
  StreamSubscription? _sub;

  @override
  void connect({
    required PusherChannelsConnectionOnDoneCallback onDoneCallback,
    required PusherChannelsConnectionOnErrorCallback onErrorCallback,
    required PusherChannelsConnectionOnEventCallback onEventCallback,
  }) {
    if (_isClosed) return;
    _channel ??= IOWebSocketChannel.connect(uri, headers: headers);
    _sub ??= _channel!.stream.listen(
      (event) => onEventCallback(event.toString()),
      cancelOnError: true,
      onDone: onDoneCallback,
      onError: onErrorCallback,
    );
  }

  @override
  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    await _sub?.cancel();
    await _channel?.sink.close();
  }

  @override
  void sendEvent(String eventEncoded) => _channel?.sink.add(eventEncoded);

  @override
  void ping() {
    sendEvent(jsonEncode({'event': 'pusher:ping', 'data': <dynamic>[]}));
  }
}

/// Realtime order notifications via Reverb private channel.
///
/// Checklist:
/// 1. Bearer + Accept → POST /broadcasting/auth
/// 2. Subscribe `private-user-orders.{userId}` (full name; no auto-prefix)
/// 3. Listen `App\Events\OrderStatusUpdateEvent`
/// 4. Host reachable from phone (not localhost)
class NotificationSocketService {
  static final NotificationSocketService _instance =
      NotificationSocketService._();
  factory NotificationSocketService() => _instance;
  NotificationSocketService._();

  final _controller = StreamController<AppNotification>.broadcast();
  Stream<AppNotification> get events => _controller.stream;

  PusherChannelsClient? _client;
  PrivateChannel? _channel;
  StreamSubscription? _connectionSub;
  StreamSubscription? _orderEventSub;
  StreamSubscription? _allEventsSub;
  StreamSubscription? _subOkSub;
  StreamSubscription? _subErrSub;
  StreamSubscription? _authErrSub;
  bool _started = false;
  bool _connecting = false;

  Future<void> initNotificationSocket() async {
    if (_started || _connecting) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token')?.trim();
    if (token == null || token.isEmpty) {
      if (kDebugMode) print('⚠️ Socket: no auth_token — skip connect');
      return;
    }

    var userId = prefs.getInt('user_id');
    userId ??= await _fetchUserId(prefs);
    if (userId == null) {
      if (kDebugMode) print('⚠️ Socket: no user_id — skip connect');
      return;
    }

    _connecting = true;
    try {
      await LocalNotificationService().init();
      await LocalNotificationService().requestPermission();

      final options = PusherChannelsOptions.fromHost(
        scheme: SocketConfig.scheme,
        host: SocketConfig.host,
        port: SocketConfig.port,
        key: SocketConfig.appKey,
        shouldSupplyMetadataQueries: true,
        metadata: PusherChannelsOptionsMetadata.byDefault(),
      );

      _client = PusherChannelsClient.custom(
        connectionDelegate: () => _HeaderWebSocketConnection(
          uri: options.uri,
          headers: const {
            'ngrok-skip-browser-warning': 'true',
          },
        ),
        connectionErrorHandler: (exception, trace, refresh) {
          if (kDebugMode) print('❌ Reverb connection: $exception');
          Future<void>.delayed(const Duration(seconds: 5), () {
            if (_started) refresh();
          });
        },
        minimumReconnectDelayDuration: const Duration(seconds: 2),
      );

      // Full name — dart_pusher_channels does NOT add private- for you.
      final channelName = SocketConfig.channelNameForUser(userId);

      _channel = _client!.privateChannel(
        channelName,
        authorizationDelegate:
            EndpointAuthorizableChannelTokenAuthorizationDelegate
                .forPrivateChannel(
          authorizationEndpoint: Uri.parse(SocketConfig.authUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );

      // Primary: OrderStatusUpdateEvent (Eng. Zeyad).
      _orderEventSub = _channel!
          .bind(SocketConfig.orderStatusEvent)
          .listen(_onChannelEvent);

      // Fallback: catch renamed broadcastAs() / other events in debug.
      if (kDebugMode) {
        _allEventsSub = _channel!.bindToAll().listen((event) {
          if (event.name.startsWith('pusher:') ||
              event.name.startsWith('pusher_internal:')) {
            return;
          }
          if (event.name == SocketConfig.orderStatusEvent) return;
          if (kDebugMode) {
            print('📥 (other) ${event.name}: ${event.data}');
          }
          _onChannelEvent(event);
        });
      }

      _connectionSub = _client!.onConnectionEstablished.listen((_) {
        if (kDebugMode) {
          print('✅ Reverb connected — subscribe $channelName');
          print('👂 listening for ${SocketConfig.orderStatusEvent}');
        }
        _channel?.subscribeIfNotUnsubscribed();
      });

      _subOkSub = _channel!.whenSubscriptionSucceeded().listen((_) {
        if (kDebugMode) {
          print('✅ Subscribed to $channelName');
          print('⏳ waiting for order status change (connection alone sends nothing)');
        }
      });
      _subErrSub = _channel!.onSubscriptionError().listen((e) {
        if (kDebugMode) print('❌ Subscribe error: ${e.data}');
      });
      _authErrSub = _channel!.onAuthenticationSubscriptionFailed().listen((e) {
        if (kDebugMode) {
          print(
            '❌ Channel auth failed (Bearer token /auth): ${e.data}',
          );
        }
      });

      if (kDebugMode) {
        print('🔌 ${SocketConfig.debugUri}');
        print('🔐 auth → ${SocketConfig.authUrl}');
        print('📡 channel → $channelName');
      }

      _started = true;
      await _client!.connect();
    } catch (e, st) {
      if (kDebugMode) {
        print('❌ Socket init failed: $e');
        print(st);
      }
      await disconnect();
    } finally {
      _connecting = false;
    }
  }

  void _onChannelEvent(ChannelReadEvent event) {
    if (event.name.startsWith('pusher:') ||
        event.name.startsWith('pusher_internal:')) {
      return;
    }
    if (kDebugMode) print('📥 ${event.name}: ${event.data}');

    final notification = AppNotification.fromPayload(
      event.data,
      fallbackId: '${event.name}_${DateTime.now().microsecondsSinceEpoch}',
    );
    if (notification == null) {
      if (kDebugMode) {
        print('⚠️ event received but payload could not be parsed as notification');
      }
      return;
    }

    if (!_controller.isClosed) _controller.add(notification);
    LocalNotificationService().show(
      id: notification.id.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      orderId: notification.orderId,
    );
  }

  Future<void> disconnect() async {
    _started = false;
    _connecting = false;
    await _orderEventSub?.cancel();
    await _allEventsSub?.cancel();
    await _connectionSub?.cancel();
    await _subOkSub?.cancel();
    await _subErrSub?.cancel();
    await _authErrSub?.cancel();
    _orderEventSub = null;
    _allEventsSub = null;
    _connectionSub = null;
    _subOkSub = null;
    _subErrSub = null;
    _authErrSub = null;
    try {
      _channel?.unsubscribe();
    } catch (_) {}
    _channel = null;
    try {
      _client?.disconnect();
      _client?.dispose();
    } catch (_) {}
    _client = null;
  }

  Future<int?> _fetchUserId(SharedPreferences prefs) async {
    try {
      final response = await DioClient().dio.get('/profile');
      var data = response.data;
      if (data is Map && data['data'] is Map) data = data['data'];
      final raw = data is Map ? data['id'] : null;
      final id = raw is num ? raw.toInt() : int.tryParse(raw?.toString() ?? '');
      if (id != null) await prefs.setInt('user_id', id);
      return id;
    } catch (e) {
      if (kDebugMode) print('❌ Socket: fetch user_id failed: $e');
      return null;
    }
  }
}
