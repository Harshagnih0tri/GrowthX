/// A document the user uploaded for the assistant to reference (RAG).
/// Mirrors the backend's `DocumentRead` schema.
class AiDocument {
  final String id;
  final String filename;
  final DateTime createdAt;
  final int chunkCount;

  const AiDocument({
    required this.id,
    required this.filename,
    required this.createdAt,
    required this.chunkCount,
  });

  factory AiDocument.fromJson(Map<String, dynamic> json) {
    return AiDocument(
      id: json['id'].toString(),
      filename: json['filename'] as String,
      createdAt: DateTime.parse(json['created_at']),
      chunkCount: (json['chunk_count'] as num?)?.toInt() ?? 0,
    );
  }
}
