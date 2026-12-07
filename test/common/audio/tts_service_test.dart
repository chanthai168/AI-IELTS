import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myfirstapp/feature/shadowing/service/tts_service.dart';

void main() {
  test(
    'requests WAV audio and extracts it from the interactions response',
    () async {
      final audioBytes = Uint8List.fromList([1, 2, 3, 4]);
      final client = _StubHttpClient(
        jsonEncode({
          'steps': [
            {
              'type': 'model_output',
              'content': [
                {'type': 'audio', 'data': base64Encode(audioBytes)},
              ],
            },
          ],
        }),
      );
      final service = GeminiTtsService(httpClient: client);
      addTearDown(service.dispose);

      final result = await service.synthesizeSpeech(
        text: 'Hello there.',
        characterId: 'Sulafat',
        tone: 'warm and clear',
      );

      expect(result, audioBytes);
      expect(client.requestUrl?.path, '/v1beta/interactions');
      final requestBody =
          jsonDecode(client.requestBody!) as Map<String, dynamic>;
      expect(requestBody['model'], 'gemini-3.8-flash-lite-tts');
      expect(requestBody['response_format'], {
        'type': 'audio',
        'mime_type': 'audio/wav',
      });
    },
  );

  test('throws when the interactions response contains no audio', () async {
    final client = _StubHttpClient(jsonEncode({'steps': []}));
    final service = GeminiTtsService(httpClient: client);
    addTearDown(service.dispose);

    expect(
      () => service.synthesizeSpeech(
        text: 'Hello there.',
        characterId: 'Sulafat',
        tone: 'warm and clear',
      ),
      throwsStateError,
    );
  });
}

class _StubHttpClient extends http.BaseClient {
  _StubHttpClient(this.responseBody);

  final String responseBody;
  Uri? requestUrl;
  String? requestBody;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final httpRequest = request as http.Request;
    requestUrl = httpRequest.url;
    requestBody = httpRequest.body;
    return http.StreamedResponse(Stream.value(utf8.encode(responseBody)), 200);
  }
}
