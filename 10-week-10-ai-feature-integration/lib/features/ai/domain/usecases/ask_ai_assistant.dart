import '../repositories/ai_assistant_repository.dart';

class AiAnswer {
  const AiAnswer({required this.text, required this.isFallback});

  final String text;
  final bool isFallback;
}

class AskAiAssistant {
  const AskAiAssistant({required this.remote, required this.fallback});

  final AiAssistantRepository remote;
  final AiAssistantRepository fallback;

  Future<AiAnswer> call(String question) async {
    final cleanQuestion = question.trim();
    if (cleanQuestion.isEmpty) {
      throw ArgumentError('Pertanyaan tidak boleh kosong.');
    }

    try {
      final answer = (await remote.ask(cleanQuestion)).trim();
      if (answer.isEmpty) throw StateError('Respons AI kosong.');
      return AiAnswer(text: answer, isFallback: false);
    } catch (_) {
      final offlineAnswer = await fallback.ask(cleanQuestion);
      return AiAnswer(text: offlineAnswer, isFallback: true);
    }
  }
}
