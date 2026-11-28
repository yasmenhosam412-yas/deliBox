class SocketConfig {
  SocketConfig._();

  /// Laravel HTTP origin. Channel auth is `$baseUrl/broadcasting/auth`.
  static const String baseUrl = 'https://api.deilbox.cloud';

  /// Reverb WebSocket: wss://{reverbHost}:{reverbPort}/app/{appKey}
  static const String reverbHost = 'api.deilbox.cloud';
  static const int reverbPort = 443;

  static const String scheme = 'wss';
  static const String host = reverbHost;
  static const int port = reverbPort;
  static const String appKey = 'c73a122877417d857b2c2d2f8fe2dfcb';

  static const String authUrl = '$baseUrl/broadcasting/auth';

  static String channelNameForUser(int userId) =>
      'private-user-orders.$userId';

  static const String orderStatusEvent = r'App\Events\OrderStatusUpdateEvent';

  static String get debugUri => '$scheme://$host:$port/app/$appKey';
}
