/// Realtime (Laravel Reverb / Pusher protocol) connection settings.
///
/// Override at build/run time without touching the code:
/// ```
/// flutter run \
///   --dart-define=REVERB_APP_KEY=your_real_key \
///   --dart-define=REVERB_HOST=api.example.com \
///   --dart-define=REVERB_SCHEME=wss \
///   --dart-define=REVERB_PORT=443
/// ```
class SocketConfig {
  static const String appKey = String.fromEnvironment(
    'REVERB_APP_KEY',
    defaultValue: '',
  );

  static const String host = String.fromEnvironment(
    'REVERB_HOST',
    defaultValue: 'enable-overtly-dorsal.ngrok-free.dev',
  );

  /// `wss` for HTTPS hosts, `ws` for plain local development.
  static const String scheme = String.fromEnvironment(
    'REVERB_SCHEME',
    defaultValue: 'wss',
  );

  /// 0 = use the scheme's default port (443 / 80).
  static const int port = int.fromEnvironment('REVERB_PORT', defaultValue: 0);

  /// Laravel's private-channel authorisation endpoint.
  static const String authUrl = String.fromEnvironment(
    'BROADCAST_AUTH_URL',
    defaultValue: 'https://enable-overtly-dorsal.ngrok-free.dev/broadcasting/auth',
  );

  static bool get isConfigured => appKey.trim().isNotEmpty;

  static Uri get socketUri => Uri(
        scheme: scheme,
        host: host,
        port: port == 0 ? null : port,
        path: '/app/$appKey',
        queryParameters: const {
          'protocol': '7',
          'client': 'delibox-flutter',
          'version': '1.0.0',
        },
      );
}
