import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/ai_document.dart';
import '../domain/chat_message.dart';
import '../domain/conversation_summary.dart';

/// Talks to the backend's /ai, /conversations and /documents endpoints.
class AssistantRepository {
  final Dio _dio = ApiClient.dio;

  /// Sends a message to the assistant. Pass the current [conversationId]
  /// to continue that thread, or null to start a new one. Returns the
  /// assistant's reply plus the conversation id (new or continued).
  Future<({String reply, String conversationId})> sendMessage(
    String message,
    String? conversationId,
  ) async {
    try {
      final response = await _dio.post(
        '/ai/chat',
        data: {
          'message': message,
          if (conversationId != null) 'conversation_id': conversationId,
        },
      );
      return (
        reply: response.data['reply'] as String,
        conversationId: response.data['conversation_id'].toString(),
      );
    } on DioException catch (e) {
      throw Exception('Failed to reach the assistant: ${_errorMessage(e)}');
    }
  }

  Future<List<ConversationSummary>> getConversations() async {
    try {
      final response = await _dio.get('/conversations/');
      final List<dynamic> data = response.data;
      final conversations =
          data.map((json) => ConversationSummary.fromJson(json)).toList();
      conversations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return conversations;
    } on DioException catch (e) {
      throw Exception('Failed to load conversation history: ${_errorMessage(e)}');
    }
  }

  Future<List<ChatMessage>> getConversationMessages(String conversationId) async {
    try {
      final response = await _dio.get('/conversations/$conversationId');
      final List<dynamic> data = response.data['messages'];
      return data.map((json) => ChatMessage.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Failed to load conversation: ${_errorMessage(e)}');
    }
  }

  Future<List<AiDocument>> getDocuments() async {
    try {
      final response = await _dio.get('/documents/');
      final List<dynamic> data = response.data;
      final documents = data.map((json) => AiDocument.fromJson(json)).toList();
      documents.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return documents;
    } on DioException catch (e) {
      throw Exception('Failed to load documents: ${_errorMessage(e)}');
    }
  }

  Future<AiDocument> uploadDocument({
    required String filePath,
    required String filename,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: filename),
      });
      final response = await _dio.post('/documents/upload', data: formData);
      return AiDocument.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to upload document: ${_errorMessage(e)}');
    }
  }

  String _errorMessage(DioException e) {
    if (e.response?.data is Map && e.response?.data['detail'] != null) {
      return e.response!.data['detail'].toString();
    }
    return e.message ?? 'Unknown network error';
  }
}
