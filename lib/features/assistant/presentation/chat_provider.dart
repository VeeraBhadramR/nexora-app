import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/chat_repository.dart';
import 'voice_service.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;
  final String? conversationId;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.conversationId,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
    String? conversationId,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      conversationId: conversationId ?? this.conversationId,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepository _repo;
  final VoiceService _voice;

  ChatNotifier(this._repo, this._voice) : super(const ChatState());

  Future<void> send(String text, {bool speakReply = false}) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(text: text.trim(), isUser: true, time: DateTime.now());
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      error: null,
    );

    try {
      final reply = await _repo.sendMessage(text.trim(), state.conversationId);
      final botMsg = ChatMessage(text: reply, isUser: false, time: DateTime.now());
      state = state.copyWith(
        messages: [...state.messages, botMsg],
        isLoading: false,
      );
      if (speakReply) {
        await _voice.speak(reply);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to get response.');
    }
  }

  void clearError() => state = state.copyWith(error: null);
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(
    ref.read(chatRepositoryProvider),
    ref.read(voiceServiceProvider),
  ),
);
