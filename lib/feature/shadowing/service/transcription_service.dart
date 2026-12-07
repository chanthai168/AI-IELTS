import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:http/http.dart' as http;
import 'package:myfirstapp/common/gemini_key.dart';

class TranscriptionService {
  TranscriptionService({
    String? apiKey,
    http.Client? client,
  })  : apiKey = GeminiKey.geminiKey,
        _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  static final _endpoint = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/'
    'models/gemini-3.5-transcribe:generateContent',
  );

  /// [path] is a file path on mobile and a blob URL on web.
  Future<String> transcribe(String path) async {
    final bytes = await XFile(path).readAsBytes();

    final res = await _client.post(
      _endpoint,
      headers: {
        'x-goog-api-key': apiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'inlineData': {
                  'mimeType': 'audio/wav',
                  'data': base64Encode(bytes),
                }
              }
            ]
          }
        ],
        'generationConfig': {
          'audioTranscriptionConfig': {
            'languageCodes': [], // auto-detect, or e.g. ['th-TH', 'en-US']
            'mode': 'SMART', // or 'VERBATIM'
          }
        },
      }),
    );

    if (res.statusCode != 200) {
      throw TranscriptionException(
        'Gemini error ${res.statusCode}: ${res.body}',
      );
    }

    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final parts = (json['candidates'] as List?)?[0]?['content']?['parts']
            as List? ??
        [];
    return parts.map((p) => p['text'] as String? ?? '').join();
  }

  void dispose() => _client.close();
}

class TranscriptionException implements Exception {
  const TranscriptionException(this.message);
  final String message;

  @override
  String toString() => message;
}