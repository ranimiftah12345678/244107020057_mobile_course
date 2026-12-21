import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/ai_key_store.dart';
import '../../data/gemini_ai_service.dart';
import '../../domain/entities/ai_message.dart';
import '../../domain/usecases/ask_ai_assistant.dart';

class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  final List<AiMessage> messages;
  final bool isLoading;
  final String? error;

  AiChatState copyWith({
    List<AiMessage>? messages,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

final aiKeyStoreProvider = Provider<AiKeyStore>((ref) {
  return SecureAiKeyStore(const FlutterSecureStorage());
});

final aiRemoteRepositoryProvider = Provider<GeminiAiService>((ref) {
  return GeminiAiService(keyStore: ref.watch(aiKeyStoreProvider));
});

final aiFallbackProvider = Provider<LocalAiFallback>((ref) {
  return LocalAiFallback();
});

final askAiAssistantProvider = Provider<AskAiAssistant>((ref) {
  return AskAiAssistant(
    remote: ref.watch(aiRemoteRepositoryProvider),
    fallback: ref.watch(aiFallbackProvider),
  );
});

class AiChatController extends Notifier<AiChatState> {
  @override
  AiChatState build() => const AiChatState();

  Future<void> ask(String question) async {
    if (state.isLoading) return;
    final cleanQuestion = question.trim();
    if (cleanQuestion.isEmpty) return;

    final userMessage = AiMessage(
      role: AiMessageRole.user,
      text: cleanQuestion,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      clearError: true,
    );

    try {
      final answer = await ref.read(askAiAssistantProvider).call(cleanQuestion);
      final assistantMessage = AiMessage(
        role: AiMessageRole.assistant,
        text: answer.text,
        createdAt: DateTime.now(),
        isFallback: answer.isFallback,
      );
      state = state.copyWith(
        messages: [...state.messages, assistantMessage],
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  void clear() => state = const AiChatState();

  void clearError() => state = state.copyWith(clearError: true);
}

final aiChatControllerProvider =
    NotifierProvider<AiChatController, AiChatState>(AiChatController.new);
