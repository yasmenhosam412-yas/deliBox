/// `{ success, message }` body returned by writes that have no extra payload.
class MessageResponse {
  final bool success;
  final String message;

  const MessageResponse({required this.success, required this.message});

  factory MessageResponse.fromJson(dynamic json) {
    if (json is! Map) {
      return const MessageResponse(success: true, message: '');
    }
    final map = Map<String, dynamic>.from(json);
    return MessageResponse(
      success: map['success'] != false,
      message: map['message']?.toString() ?? '',
    );
  }
}
