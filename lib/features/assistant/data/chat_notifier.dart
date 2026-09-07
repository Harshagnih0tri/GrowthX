import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/chat_message.dart';
import 'assistant_repository.dart';

class ChatState {
  final List<ChatMessage> messages;
  final String? conversationId;
  final bool isSending;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.conversationId,
    this.isSending = false,
    this.error,
  });

  bool get isEmpty => messages.isEmpty;

  ChatState copyWith({
    List<ChatMessage>? messages,
    String? conversationId,
    bool? isSending,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      conversationId: conversationId ?? this.conversationId,
      isSending: isSending ?? this.isSending,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Drives a single active chat thread with the AI assistant: sending
/// messages, showing the optimistic user bubble immediately, swapping in
/// the assistant's reply, and switching between conversations.
class ChatNotifier extends StateNotifier<ChatState> {
  final AssistantRepository _repository = AssistantRepository();

  ChatNotifier() : super(const ChatState());

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isSending) return;

    final optimistic = ChatMessage.optimisticUser(trimmed);
    state = state.copyWith(
      messages: [...state.messages, optimistic],
      isSending: true,
      clearError: true,
    );

    try {
      final result = await _repository.sendMessage(trimmed, state.conversationId);
      final reply = ChatMessage(
        localId: 'reply-${DateTime.now().microsecondsSinceEpoch}',
        role: 'assistant',
        content: result.reply,
        createdAt: DateTime.now(),
      );
      state = state.copyWith(
        messages: [...state.messages, reply],
        conversationId: result.conversationId,
        isSending: false,
      );
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> openConversation(String conversationId) async {
    state = const ChatState().copyWith(isSending: true);
    try {
      final messages = await _repository.getConversationMessages(conversationId);
      state = ChatState(messages: messages, conversationId: conversationId);
    } catch (e) {
      state = ChatState(error: e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void startNewChat() {
    state = const ChatState();
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(),
);
