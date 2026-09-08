import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/base_notifier.dart';
import '../domain/ai_document.dart';
import 'assistant_repository.dart';

/// Backs the list of documents uploaded for the assistant to reference.
class DocumentsNotifier extends BaseNotifier<AiDocument> {
  final AssistantRepository _repository = AssistantRepository();

  DocumentsNotifier() {
    load();
  }

  @override
  Future<List<AiDocument>> fetchData() => _repository.getDocuments();

  /// Uploads a file and refreshes the list. Returns an error message on
  /// failure, or null on success.
  Future<String?> upload({required String filePath, required String filename}) async {
    try {
      await _repository.uploadDocument(filePath: filePath, filename: filename);
      await refresh();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }
}

final documentsProvider =
    StateNotifierProvider.autoDispose<DocumentsNotifier, AsyncValue<List<AiDocument>>>(
  (ref) => DocumentsNotifier(),
);

/// Tracks whether an upload is in flight, kept separate from the list
/// state so the existing document list stays on screen (no loading
/// flicker) while a new file uploads.
final documentUploadingProvider = StateProvider<bool>((ref) => false);
