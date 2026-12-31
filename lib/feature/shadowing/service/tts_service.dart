import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';

class GeminiTtsService {
  GeminiTtsService({
    required this._settings,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  final AppSettings _settings;
  
  /// Sends [text], [characterId] (voice name/ID), and [tone] to Gemini,
  /// decodes the response and returns WAV file bytes.
  Future<Uint8List> synthesizeSpeech({
    required String text,
    required String characterId,
    required String tone,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/interactions',
    );
    final textInput = <String, Object>{'type': 'text', 'text': text};
    if (tone.trim().isNotEmpty) {
      textInput['annotations'] = [
        {'type': 'speech_metadata', 'style': tone.trim()},
      ];
    }

    final payload = {
      'model': _settings.ttsModel,
      'input': [
        {
          'type': 'user_input',
          'content': [textInput],
        },
      ],
      'response_format': {'type': 'audio', 'mime_type': 'audio/wav'},
      'generation_config': {
        'speech_config': [
          {'voice': characterId},
        ],
      },
    };

    final response = await _httpClient.post(
      uri,
      headers: {'Content-Type': 'application/json', 'x-goog-api-key': _settings.apiKey},
      body: jsonEncode(payload),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Gemini TTS request failed (${response.statusCode}): ${response.body}',
        uri: uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Gemini TTS response was not a JSON object.');
    }

    final base64Audio = _extractBase64Audio(decoded);

    if (base64Audio == null || base64Audio.isEmpty) {
      throw StateError('No audio data found in Gemini response.');
    }

    return base64Decode(base64Audio);
  }

  String? _extractBase64Audio(Map<String, dynamic> body) {
    final steps = body['steps'];
    if (steps is! List) return null;

    for (final step in steps.reversed) {
      if (step is! Map<String, dynamic>) continue;
      final content = step['content'];
      if (content is! List) continue;

      for (final part in content) {
        if (part is Map<String, dynamic> && part['type'] == 'audio') {
          final data = part['data'];
          if (data is String && data.isNotEmpty) {
            return data;
          }
        }
      }
    }
    return null;
  }

  void dispose() {
    _httpClient.close();
  }
}
