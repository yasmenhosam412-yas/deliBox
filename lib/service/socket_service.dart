import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_pusher_channels/dart_pusher_channels.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/dio_client.dart';
import '../core/network/socket_config.dart';
import '../features/orders/models/order_model.dart';
import '../features/orders/models/order_status.dart';
import 'local_notification_service.dart';
import 'pending_rating_service.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final int? orderId;
  final int? storeId;
  final String? status;
  final bool isCustomOrder;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.orderId,
    this.storeId,
    this.status,
    this.isCustomOrder = false,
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
    final storeIdRaw = pick(['store_id', 'storeId']) ?? orderMap?['store_id'];
    final storeId = storeIdRaw is num
        ? storeIdRaw.toInt()
        : int.tryParse(storeIdRaw?.toString() ?? '');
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
      storeId: storeId,
      status: status,
      isCustomOrder: OrderModel.looksLikeCustomOrder(map) ||
          (inner != null && OrderModel.looksLikeCustomOrder(inner)) ||
          (orderMap != null &&
              OrderModel.looksLikeCustomOrder(
                Map<String, dynamic>.from(orderMap),
              )),
    );
  }

  Map<String, dynamic> toForwardMap() => {
    'id': id,
    'title': title,
    'body': body,
    if (orderId != null) 'order_id': orderId,
    if (storeId != null) 'store_id': storeId,
    if (status != null && status!.isNotEmpty) 'status': status,
    if (isCustomOrder) 'is_custom_order': true,
  };

  bool get isDelivered {
    if (status != null &&
        OrderStatus.parse(status).stage == OrderStage.delivered) {
      return true;
    }
    final text = '$title $body'.toLowerCase();
    return text.contains('delivered') ||
        text.contains('تم التوصيل') ||
        text.contains('تم التسليم') ||
        text.contains('مكتمل');
  }
}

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
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;

  /// True after `/app/{key}` returns 404. Stops the reconnect loop until logout
  /// or a fresh login.
  bool _endpointUnavailable = false;

  static const _maxReconnectAttempts = 3;

  bool backgroundAlertsOnly = false;

  void Function(AppNotification notification)? onNotification;
  Future<void> ensureConnected() async {
    if (_endpointUnavailable) return;
    if (!_started) {
      await initNotificationSocket();
      return;
    }
    try {
      await _client?.connect();
    } catch (e) {
      if (kDebugMode) print('❌ Socket resume failed: $e');
    }
  }

  void deliverFromBackground(Map<String, dynamic> data) {
    final notification = AppNotification.fromPayload(data);
    if (notification == null) return;
    _publish(notification, showSystem: false);
  }

  Future<void> initNotificationSocket() async {
    if (_started || _connecting || _endpointUnavailable) return;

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
      final endpointReady = await _probeReverbEndpoint();
      if (!endpointReady) {
        _endpointUnavailable = true;
        if (kDebugMode) {
          print(
            '⛔ Reverb ${SocketConfig.debugUri} is unavailable — skip connect',
          );
        }
        return;
      }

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

      _client = PusherChannelsClient.websocket(
        options: options,
        connectionErrorHandler: (exception, trace, refresh) {
          if (kDebugMode) print('❌ Reverb connection: $exception');
          // Stop the library auto-reconnect immediately. onDone would otherwise
          // retry as soon as the failed handshake closes.
          try {
            _client?.disconnect();
          } catch (_) {}
          if (_isPermanentFailure(exception)) {
            unawaited(_stopBecauseEndpointMissing());
            return;
          }
          _scheduleReconnect();
        },
        minimumReconnectDelayDuration: const Duration(seconds: 30),
      );

      final channelName = SocketConfig.channelNameForUser(userId);

      _channel = _client!.privateChannel(
        channelName,
        authorizationDelegate:
            EndpointAuthorizableChannelTokenAuthorizationDelegate.forPrivateChannel(
              authorizationEndpoint: Uri.parse(SocketConfig.authUrl),
              headers: {
                'Authorization': 'Bearer $token',
                'Accept': 'application/json',
                if (kDebugMode) 'ngrok-skip-browser-warning': 'true',
              },
            ),
      );

      _orderEventSub = _channel!
          .bind(SocketConfig.orderStatusEvent)
          .listen(_onChannelEvent);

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

      _connectionSub = _client!.onConnectionEstablished.listen((_) {
        _reconnectAttempts = 0;
        _reconnectTimer?.cancel();
        if (kDebugMode) {
          print('✅ Reverb connected — subscribe $channelName');
          print('👂 listening for ${SocketConfig.orderStatusEvent}');
        }
        _channel?.subscribeIfNotUnsubscribed();
      });

      _subOkSub = _channel!.whenSubscriptionSucceeded().listen((_) {
        if (kDebugMode) {
          print('✅ Subscribed to $channelName');
          print(
            '⏳ waiting for order status change (connection alone sends nothing)',
          );
        }
      });
      _subErrSub = _channel!.onSubscriptionError().listen((e) {
        if (kDebugMode) print('❌ Subscribe error: ${e.data}');
      });
      _authErrSub = _channel!.onAuthenticationSubscriptionFailed().listen((e) {
        if (kDebugMode) {
          print('❌ Channel auth failed (Bearer token /auth): ${e.data}');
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
        print(
          '⚠️ event received but payload could not be parsed as notification',
        );
      }
      return;
    }

    _publish(notification, showSystem: true);
    onNotification?.call(notification);
  }

  void _publish(AppNotification notification, {required bool showSystem}) {
    if (backgroundAlertsOnly) {
      if (showSystem) unawaited(_showAlert(notification));
      return;
    }
    if (!_controller.isClosed) _controller.add(notification);
    if (showSystem) unawaited(_showAlert(notification, skipIfService: true));

    // Delivered place order → open rating screen immediately.
    if (notification.orderId != null &&
        notification.isDelivered &&
        !notification.isCustomOrder) {
      PendingRatingService.instance.openRatingForDeliveredOrder(
        orderId: notification.orderId!,
        storeId: notification.storeId,
      );
    }
  }

  Future<void> _showAlert(
    AppNotification notification, {
    bool skipIfService = false,
  }) async {
    if (skipIfService) {
      try {
        if (await FlutterForegroundTask.isRunningService) return;
      } catch (_) {}
    }
    await LocalNotificationService().show(
      id: notification.id.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      orderId: notification.orderId,
      status: notification.status,
      isCustomOrder: notification.isCustomOrder,
    );
  }

  Future<bool> _probeReverbEndpoint() async {
    final client = HttpClient();
    try {
      final uri = Uri(
        scheme: 'https',
        host: SocketConfig.host,
        port: SocketConfig.port,
        path: '/app/${SocketConfig.appKey}',
      );
      final request = await client.getUrl(uri).timeout(
        const Duration(seconds: 8),
      );
      if (kDebugMode) {
        request.headers.set('ngrok-skip-browser-warning', 'true');
      }
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      final status = response.statusCode;
      await response.drain<void>();
      if (kDebugMode) {
        print('🔎 Reverb probe ${uri.path} → $status');
      }
      // 404 means Reverb is not mounted on this host. Do not open a socket.
      return status != 404;
    } catch (e) {
      if (kDebugMode) print('⚠️ Reverb probe failed: $e');
      // Network blip: allow one socket attempt; failures still back off.
      return true;
    } finally {
      client.close(force: true);
    }
  }

  bool _isPermanentFailure(dynamic exception) {
    final text = exception.toString().toLowerCase();
    return text.contains('404') ||
        text.contains('not found') ||
        text.contains('was not upgraded');
  }

  void _scheduleReconnect() {
    if (_endpointUnavailable || !_started) return;
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      if (kDebugMode) {
        print('⛔ Reverb reconnect limit reached — stop retrying');
      }
      unawaited(disconnect(resetAvailability: false));
      _endpointUnavailable = true;
      return;
    }

    _reconnectAttempts++;
    final delay = Duration(seconds: 30 * _reconnectAttempts);
    if (kDebugMode) {
      print(
        '⏳ Reverb retry $_reconnectAttempts/$_maxReconnectAttempts in ${delay.inSeconds}s',
      );
    }
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      if (!_started || _endpointUnavailable) return;
      unawaited(_client?.connect() ?? Future.value());
    });
  }

  Future<void> _stopBecauseEndpointMissing() async {
    if (_endpointUnavailable) return;
    _endpointUnavailable = true;
    _reconnectTimer?.cancel();
    if (kDebugMode) {
      print(
        '⛔ Reverb ${SocketConfig.debugUri} failed handshake — stop reconnecting',
      );
    }
    try {
      await _client?.disconnect();
    } catch (_) {}
    await disconnect(resetAvailability: false);
  }

  Future<void> disconnect({bool resetAvailability = true}) async {
    _started = false;
    _connecting = false;
    _reconnectAttempts = 0;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    if (resetAvailability) _endpointUnavailable = false;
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
