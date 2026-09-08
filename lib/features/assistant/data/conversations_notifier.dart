import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/base_notifier.dart';
import '../domain/conversation_summary.dart';
import 'assistant_repository.dart';

/// Backs the "history" list of past chats with the assistant.
class ConversationsNotifier extends BaseNotifier<ConversationSummary> {
  final AssistantRepository _repository = AssistantRepository();

  ConversationsNotifier() {
    load();
  }

  @override
  Future<List<ConversationSummary>> fetchData() => _repository.getConversations();
}

final conversationsProvider =
    StateNotifierProvider.autoDispose<ConversationsNotifier, AsyncValue<List<ConversationSummary>>>(
  (ref) => ConversationsNotifier(),
);
