import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:week12_testing_quality_assurance/features/ai/data/ai_key_store.dart';
import 'package:week12_testing_quality_assurance/features/ai/data/gemini_ai_service.dart';
import 'package:week12_testing_quality_assurance/features/ai/domain/repositories/ai_assistant_repository.dart';
import 'package:week12_testing_quality_assurance/features/ai/domain/usecases/ask_ai_assistant.dart';

class FakeRepository implements AiAssistantRepository {
  FakeRepository(this.answer, {this.shouldFail = false});

  final String answer;
  final bool shouldFail;
  String? receivedQuestion;

  @override
  Future<String> ask(String question) async {
    receivedQuestion = question;
    if (shouldFail) throw StateError('network down');
    return answer;
  }
}

class FakeKeyStore implements AiKeyStore {
  FakeKeyStore([this.value]);

  String? value;

  @override
  Future<void> deleteKey() async => value = null;

  @override
  Future<String?> readKey() async => value;

  @override
  Future<void> saveKey(String key) async => value = key;
}

class FakeHttpClient extends http.BaseClient {
  FakeHttpClient(this.body, {this.statusCode = 200});

  final String body;
  final int statusCode;
  Uri? requestedUri;
  String? requestBody;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requestedUri = request.url;
    requestBody = await request.finalize().bytesToString();
    return http.StreamedResponse(
      Stream.value(utf8.encode(body)),
      statusCode,
      headers: {'content-type': 'application/json'},
    );
  }
}

void main() {
  group('AskAiAssistant', () {
    test('trim pertanyaan dan memakai respons remote', () async {
      final remote = FakeRepository('Jawaban AI');
      final useCase = AskAiAssistant(
        remote: remote,
        fallback: FakeRepository('offline'),
      );

      final result = await useCase.call('  Halo AI  ');

      expect(result.text, 'Jawaban AI');
      expect(result.isFallback, isFalse);
      expect(remote.receivedQuestion, 'Halo AI');
    });

    test('remote gagal lalu memakai fallback lokal', () async {
      final result = await AskAiAssistant(
        remote: FakeRepository('', shouldFail: true),
        fallback: FakeRepository('Jawaban offline'),
      ).call('Tes offline');

      expect(result.text, 'Jawaban offline');
      expect(result.isFallback, isTrue);
    });

    test('pertanyaan kosong ditolak sebelum request', () {
      expect(
        AskAiAssistant(
          remote: FakeRepository('remote'),
          fallback: FakeRepository('fallback'),
        ).call('   '),
        throwsArgumentError,
      );
    });
  });

  test('GeminiAiService membaca key dan mengirim system prompt', () async {
    final client = FakeHttpClient(
      jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'Halo dari Gemini'},
              ],
            },
          },
        ],
      }),
    );
    final service = GeminiAiService(
      keyStore: FakeKeyStore('test-key'),
      client: client,
    );

    final result = await service.ask('Apa itu Clean Notes?');
    final sent = jsonDecode(client.requestBody!) as Map<String, dynamic>;

    expect(result, 'Halo dari Gemini');
    expect(client.requestedUri?.queryParameters['key'], 'test-key');
    expect(sent['systemInstruction'], isNotNull);
    expect(sent['contents'], isNotEmpty);
  });

  test('GeminiAiService menolak request tanpa API key', () {
    final service = GeminiAiService(
      keyStore: FakeKeyStore(),
      client: FakeHttpClient('{}'),
    );

    expect(() => service.ask('Halo'), throwsStateError);
  });
}
