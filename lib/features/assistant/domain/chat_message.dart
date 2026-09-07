/// A single message in a conversation with the AI assistant.
///
/// Mirrors the backend's `MessageRead` schema. `localId` is only set for
/// an optimistic user message that hasn't round-tripped through the
/// server yet (used to key the widget in the list before we have a real
/// server id).
class ChatMessage {
  final String? id;
  final String localId;
  final String role;
  final String content;
  final DateTime createdAt;

  const ChatMessage({
    this.id,
    required this.localId,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  bool get isUser => role == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'].toString(),
      localId: json['id'].toString(),
      role: json['role'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  factory ChatMessage.optimisticUser(String content) {
    final now = DateTime.now();
    return ChatMessage(
      localId: 'local-${now.microsecondsSinceEpoch}',
      role: 'user',
      content: content,
      createdAt: now,
    );
  }

  ChatMessage copyWith({String? id}) {
    return ChatMessage(
      id: id ?? this.id,
      localId: localId,
      role: role,
      content: content,
      createdAt: createdAt,
    );
  }
}
