/// `GET /profile` and `PUT /profile`.
///
/// The user object is either `data` or the root map itself.
class ProfileResponse {
  final bool success;
  final String message;
  final Map<String, dynamic> user;

  const ProfileResponse({
    required this.success,
    required this.message,
    required this.user,
  });

  factory ProfileResponse.fromJson(dynamic json) {
    if (json is! Map) {
      return const ProfileResponse(success: false, message: '', user: {});
    }
    final root = Map<String, dynamic>.from(json);
    final nested = root['data'];
    final user = nested is Map
        ? Map<String, dynamic>.from(nested)
        : Map<String, dynamic>.from(root);
    return ProfileResponse(
      success: root['success'] != false,
      message: root['message']?.toString() ?? '',
      user: user,
    );
  }
}
