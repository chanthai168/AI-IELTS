import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myfirstapp/feature/listening_reading/service/gemini_client.dart';

void main() {
  test('streams text from Gemini SSE events as they arrive', () async {
    final firstEvent = jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': 'First '},
            ],
          },
        },
      ],
    });
    final secondEvent = jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': 'second'},
            ],
          },
        },
      ],
    });
    final responseStream = StreamController<List<int>>();
    final fakeClient = _FakeHttpClient(
      http.StreamedResponse(responseStream.stream, 200),
    );
    final client = GeminiJsonClient(apiKey: 'test-key', httpClient: fakeClient);
    final firstChunk = Completer<String>();
    final streamDone = Completer<void>();
    final chunks = <String>[];

    client
        .generateTextStream(
          systemInstruction: 'Stream test',
          userPrompt: 'Write a passage',
        )
        .listen(
          (chunk) {
            chunks.add(chunk);
            if (!firstChunk.isCompleted) firstChunk.complete(chunk);
          },
          onError: streamDone.completeError,
          onDone: streamDone.complete,
        );

    responseStream.add(utf8.encode('data: $firstEvent\n\n'));
    expect(await firstChunk.future, 'First ');
    expect(streamDone.isCompleted, isFalse);

    responseStream.add(utf8.encode('data: $secondEvent\n\n'));
    await responseStream.close();
    await streamDone.future;

    expect(chunks, ['First ', 'second']);
    expect(fakeClient.request?.url.path, contains(':streamGenerateContent'));
    expect(fakeClient.request?.url.queryParameters['alt'], 'sse');
  });

  test('surfaces Gemini streaming HTTP failures', () async {
    final fakeClient = _FakeHttpClient(
      http.StreamedResponse(Stream.value(utf8.encode('rate limited')), 429),
    );
    final client = GeminiJsonClient(apiKey: 'test-key', httpClient: fakeClient);

    await expectLater(
      client
          .generateTextStream(
            systemInstruction: 'Stream test',
            userPrompt: 'Write a passage',
          )
          .toList(),
      throwsA(isA<Exception>()),
    );
  });
}

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.response);

  final http.StreamedResponse response;
  http.BaseRequest? request;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    this.request = request;
    return response;
  }
}
