/// Laravel Reverb — local URL from backend:
///   ws://127.0.0.1:8080/app/yfl119i7p5z4ctn8szbu
///
/// Real Android device: forward the port to the PC first:
///   adb reverse tcp:8080 tcp:8080
/// Then 127.0.0.1 on the phone reaches Reverb on the PC.
///
/// Channel: private-user-orders.{userId}
/// Event:   App\Events\OrderStatusUpdateEvent
class SocketConfig {
  SocketConfig._();

  static const String scheme = 'ws';
  static const String host = '127.0.0.1';
  static const int port = 8080;
  static const String appKey = 'yfl119i7p5z4ctn8szbu';

  /// Auth stays on the API (ngrok / remote).
  static const String authUrl =
      'https://enable-overtly-dorsal.ngrok-free.dev/api/broadcasting/auth';

  static String channelNameForUser(int userId) => 'private-user-orders.$userId';

  static const String orderStatusEvent = r'App\Events\OrderStatusUpdateEvent';

  static String get debugUri => 'ws://$host:$port/app/$appKey';
}
