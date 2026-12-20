/// `POST /custom-orders/uploads`.
class UploadUrlResponse {
  final bool success;
  final String message;
  final String key;
  final String uploadUrl;
  final Map<String, String> headers;
  final String? expiresAt;

  const UploadUrlResponse({
    required this.success,
    required this.message,
    required this.key,
    required this.uploadUrl,
    this.headers = const {},
    this.expiresAt,
  });

  factory UploadUrlResponse.fromJson(dynamic json) {
    final root = json is Map ? json : const <String, dynamic>{};
    final data = root['data'] is Map ? root['data'] as Map : root;
    final rawHeaders = data['headers'];

    return UploadUrlResponse(
      success: root['success'] != false,
      message: (root['message'] ?? '').toString().trim(),
      key: (data['key'] ?? '').toString().trim(),
      uploadUrl: (data['upload_url'] ?? '').toString().trim(),
      headers: rawHeaders is Map
          ? rawHeaders.map(
              (key, value) => MapEntry('$key', value.toString()),
            )
          : const {},
      expiresAt: data['expires_at']?.toString(),
    );
  }

  String get contentType =>
      headers['Content-Type'] ?? headers['content-type'] ?? '';
}
