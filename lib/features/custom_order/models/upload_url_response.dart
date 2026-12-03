/// `POST /custom-orders/uploads`.
class UploadUrlResponse {
  final String? uploadUrl;
  final String? fileUrl;
  final Map<String, dynamic> headers;
  final List<String> imageUrls;

  const UploadUrlResponse({
    this.uploadUrl,
    this.fileUrl,
    this.headers = const {},
    this.imageUrls = const [],
  });

  factory UploadUrlResponse.fromJson(dynamic json) {
    final maps = <Map>[
      if (json is Map) json,
      if (json is Map && json['data'] is Map) json['data'] as Map,
    ];

    String? uploadUrl;
    String? fileUrl;
    Map<String, dynamic> headers = const {};
    for (final map in maps) {
      final upload =
          map['upload_url'] ?? map['signed_url'] ?? map['presigned_url'];
      final uploadText = upload?.toString().trim() ?? '';
      if (uploadText.isEmpty) continue;
      final file =
          map['file_url'] ?? map['public_url'] ?? map['url'] ?? map['path'];
      final fileText = file?.toString().trim() ?? '';
      final rawHeaders = map['headers'];
      uploadUrl = uploadText;
      fileUrl = fileText.isEmpty || fileText == uploadText ? null : fileText;
      headers = rawHeaders is Map
          ? rawHeaders.map((key, value) => MapEntry('$key', value))
          : const {};
      break;
    }

    return UploadUrlResponse(
      uploadUrl: uploadUrl,
      fileUrl: fileUrl,
      headers: headers,
      imageUrls: json is Map
          ? _collectImageUrls(json['data'] ?? json)
          : const [],
    );
  }

  static List<String> _collectImageUrls(dynamic node) {
    if (node is String) {
      final text = node.trim();
      return text.isEmpty ? const [] : [text];
    }
    if (node is List) {
      return [for (final item in node) ..._collectImageUrls(item)];
    }
    if (node is! Map) return const [];

    const keys = [
      'url',
      'path',
      'image',
      'image_url',
      'file_url',
      'public_url',
      'full_url',
      'original_url',
      'location',
      'images',
      'urls',
      'paths',
      'files',
    ];
    return [
      for (final key in keys)
        if (node[key] != null) ..._collectImageUrls(node[key]),
    ];
  }
}
