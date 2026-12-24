import 'api_config.dart';

class SocketConfig {
  SocketConfig._();

  /// Laravel HTTP origin. Channel auth is `$baseUrl/broadcasting/auth`.
  /// Follows [ApiConfig.origin] (cloud API unless debug is pointed at ngrok).
  static String get baseUrl => ApiConfig.origin;

  /// Reverb WebSocket: wss://{reverbHost}:{reverbPort}/app/{appKey}
  static String get reverbHost => ApiConfig.host;
  static const int reverbPort = 443;

  static const String scheme = 'wss';
  static String get host => reverbHost;
  static const int port = reverbPort;
  static const String appKey = 'c73a122877417d857b2c2d2f8fe2dfcb';

  static String get authUrl => '$baseUrl/broadcasting/auth';

  static String channelNameForUser(int userId) =>
      'private-user-orders.$userId';

  static const String orderStatusEvent = r'App\Events\OrderStatusUpdateEvent';

  static String get debugUri => '$scheme://$host:$port/app/$appKey';
}
