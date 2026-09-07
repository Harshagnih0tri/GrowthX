/// One entry in the assistant's chat history list.
/// Mirrors the backend's `ConversationSummary` schema.
class ConversationSummary {
  final String id;
  final DateTime createdAt;
  final String preview;

  const ConversationSummary({
    required this.id,
    required this.createdAt,
    required this.preview,
  });

  factory ConversationSummary.fromJson(Map<String, dynamic> json) {
    return ConversationSummary(
      id: json['id'].toString(),
      createdAt: DateTime.parse(json['created_at']),
      preview: json['preview'] as String? ?? '',
    );
  }
}
