import 'package:flutter/foundation.dart';

/// API / realtime hosts.
/// Debug and release both use the DeliBox cloud API. Set
/// [useProductionServer] to false to point debug at the ngrok tunnel.
class ApiConfig {
  ApiConfig._();

  /// Flip to false to debug against the local ngrok backend.
  static const bool useProductionServer = true;

  static const String _debugOrigin =
      'https://enable-overtly-dorsal.ngrok-free.dev';
  static const String _productionOrigin = 'https://api.deilbox.cloud';

  /// Server origin without the client API path.
  static String get origin =>
      (kDebugMode && !useProductionServer) ? _debugOrigin : _productionOrigin;

  static const String _clientPath = '/api/v1/client';

  /// REST base used by Dio / Retrofit.
  static String get clientBaseUrl => '$origin$_clientPath';

  /// Host only (for Reverb / WebSocket).
  static String get host => Uri.parse(origin).host;
}
