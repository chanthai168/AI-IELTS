import 'dart:convert';

import 'package:http/http.dart' as http;

class GeminiJsonClient {
  final String apiKey;
  final String model;
  final http.Client? httpClient;

  GeminiJsonClient({
    required this.apiKey,
    this.model = 'gemini-3.1-flash-lite',
    this.httpClient,
  });

  Stream<String> generateTextStream({
    required String systemInstruction,
    required String userPrompt,
    double temperature = 0.7,
  }) async* {
    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$model:streamGenerateContent',
      {'key': apiKey, 'alt': 'sse'},
    );
    final request = http.Request('POST', uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'text/event-stream'
      ..body = jsonEncode({
        'systemInstruction': {
          'parts': [
            {'text': systemInstruction},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': userPrompt},
            ],
          },
        ],
        'generationConfig': {'temperature': temperature},
      });

    final client = httpClient ?? http.Client();
    try {
      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final body = await response.stream.bytesToString();
        throw Exception('Gemini API error (${response.statusCode}): $body');
      }

      final dataLines = <String>[];
      final lines = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());
      await for (final line in lines) {
        if (line.isEmpty) {
          final text = _extractSseText(dataLines);
          dataLines.clear();
          if (text.isNotEmpty) yield text;
        } else if (line.startsWith('data:')) {
          dataLines.add(line.substring(5).trimLeft());
        }
      }

      final remainingText = _extractSseText(dataLines);
      if (remainingText.isNotEmpty) yield remainingText;
    } finally {
      if (httpClient == null) client.close();
    }
  }

  Future<Map<String, dynamic>> generateJson({
    required String systemInstruction,
    required String userPrompt,
    double temperature = 0.7,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );

    final requestBody = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': systemInstruction},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': userPrompt},
          ],
        },
      ],
      'generationConfig': {
        'temperature': temperature,
        'responseMimeType': 'application/json',
      },
    });
    final client = httpClient;
    final response = client == null
        ? await http.post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: requestBody,
          )
        : await client.post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: requestBody,
          );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini API error (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('No response returned from Gemini.');
    }

    final text = candidates[0]['content']['parts'][0]['text'] as String;
    return jsonDecode(text) as Map<String, dynamic>;
  }

  String _extractSseText(List<String> dataLines) {
    if (dataLines.isEmpty) return '';

    final data = dataLines.join('\n').trim();
    if (data.isEmpty || data == '[DONE]') return '';

    final decoded = jsonDecode(data);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Gemini stream event was not a JSON object.');
    }

    final candidates = decoded['candidates'];
    if (candidates is! List) return '';

    final text = StringBuffer();
    for (final candidate in candidates) {
      if (candidate is! Map<String, dynamic>) continue;
      final content = candidate['content'];
      if (content is! Map<String, dynamic>) continue;
      final parts = content['parts'];
      if (parts is! List) continue;

      for (final part in parts) {
        if (part is Map<String, dynamic> && part['text'] is String) {
          text.write(part['text'] as String);
        }
      }
    }
    return text.toString();
  }
}
