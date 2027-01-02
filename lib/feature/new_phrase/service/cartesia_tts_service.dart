import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';

class CartesiaTtsService {
  CartesiaTtsService({
    required this.settings,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsClient = httpClient == null;

  static final _endpoint = Uri.https('api.cartesia.ai', '/tts/bytes');
  static const _apiVersion = '2026-08-14';
  static const _modelId = 'sonic-3.6';

  final AppSettings settings;
  final http.Client _httpClient;
  final bool _ownsClient;

  Future<Uint8List> synthesizeSpeech(String text) async {
    final transcript = text.trim();
    if (transcript.isEmpty) {
      throw ArgumentError.value(text, 'text', 'Speech text must not be empty.');
    }

    final apiKey = settings.cartesiaApiKey.trim();
    if (apiKey.isEmpty) {
      throw StateError('Add a Cartesia API key in Settings to play audio.');
    }
    final voiceProfile = settings.activeCartesiaVoiceProfile;
    if (voiceProfile == null) {
      throw StateError('Choose an active Cartesia voice profile in Settings.');
    }

    final response = await _httpClient
        .post(
          _endpoint,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
            'Cartesia-Version': _apiVersion,
          },
          body: jsonEncode({
            'model_id': _modelId,
            'transcript': transcript,
            'voice': voiceProfile.voiceId,
            'output_format': {
              'container': 'wav',
              'encoding': 'pcm_s16le',
              'sample_rate': 44100,
            },
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _errorMessage(response.body, apiKey);
      throw http.ClientException(
        'Cartesia TTS request failed (${response.statusCode}): $message',
        _endpoint,
      );
    }
    if (response.bodyBytes.isEmpty) {
      throw const FormatException('Cartesia returned empty audio data.');
    }
    return response.bodyBytes;
  }

  void dispose() {
    if (_ownsClient) _httpClient.close();
  }

  String _errorMessage(String body, String apiKey) {
    String message = 'No error details were returned.';
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is String && error.trim().isNotEmpty) {
          message = error.trim();
        } else if (error is Map<String, dynamic>) {
          final detail = error['message'] ?? error['detail'];
          if (detail is String && detail.trim().isNotEmpty) {
            message = detail.trim();
          }
        }
        final detail = decoded['message'] ?? decoded['detail'];
        if (detail is String && detail.trim().isNotEmpty) {
          message = detail.trim();
        }
      }
    } on FormatException {
      if (body.trim().isNotEmpty) message = body.trim();
    }

    return message.replaceAll(apiKey, '[redacted]');
  }
}
