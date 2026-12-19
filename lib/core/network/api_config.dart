import 'package:flutter/foundation.dart';

/// API / realtime hosts.
/// Debug builds use the ngrok tunnel; release/profile builds use the DeliBox cloud API.
class ApiConfig {
  ApiConfig._();

  static const String _debugOrigin =
      'https://enable-overtly-dorsal.ngrok-free.dev';
  static const String _productionOrigin = 'https://api.deilbox.cloud';

  /// Server origin without the client API path.
  static String get origin => kDebugMode ? _debugOrigin : _productionOrigin;

  static const String _clientPath = '/api/v1/client';

  /// REST base used by Dio / Retrofit.
  static String get clientBaseUrl => '$origin$_clientPath';

  /// Host only (for Reverb / WebSocket).
  static String get host => Uri.parse(origin).host;
}
