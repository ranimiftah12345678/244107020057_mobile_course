import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/repositories/ai_assistant_repository.dart';
import 'ai_key_store.dart';

class GeminiAiService implements AiAssistantRepository {
  GeminiAiService({
    required this.keyStore,
    http.Client? client,
    this.model = 'gemini-2.0-flash',
  }) : client = client ?? http.Client();

  final AiKeyStore keyStore;
  final http.Client client;
  final String model;

  static const systemPrompt =
      'Kamu adalah asisten Clean Notes yang ramah. Jawab dalam Bahasa Indonesia, '
      'maksimal 3 kalimat, jangan meminta atau mengungkap data pribadi, dan '
      'akui jika tidak mengetahui jawaban.';

  @override
  Future<String> ask(String question) async {
    final apiKey = (await keyStore.readKey())?.trim();
    if (apiKey == null || apiKey.isEmpty) {
      throw StateError('API key belum disimpan.');
    }

    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$model:generateContent',
      {'key': apiKey},
    );
    final response = await client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': systemPrompt},
              ],
            },
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {'text': question},
                ],
              },
            ],
            'generationConfig': {'temperature': 0.2, 'maxOutputTokens': 256},
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('AI request failed: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = body['candidates'] as List<dynamic>?;
    final candidate = candidates?.isNotEmpty == true
        ? candidates!.first as Map<String, dynamic>
        : null;
    final content = candidate?['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    final firstPart = parts?.isNotEmpty == true
        ? parts!.first as Map<String, dynamic>
        : null;
    final text = firstPart?['text'] as String?;
    if (text == null || text.trim().isEmpty) {
      throw StateError('AI response tidak memiliki teks.');
    }
    return text;
  }
}

class LocalAiFallback implements AiAssistantRepository {
  @override
  Future<String> ask(String question) async {
    final lower = question.toLowerCase();
    if (lower.contains('offline') || lower.contains('api')) {
      return 'Mode offline aktif. Simpan API key untuk menghubungkan asisten ke layanan AI.';
    }
    return 'Asisten lokal belum terhubung ke internet. Coba lagi nanti atau simpan API key pada pengaturan AI.';
  }
}
