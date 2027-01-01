import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:myfirstapp/feature/speech_to_speech/model/casual_chat_models.dart';

class CasualEvaluationService {
  final String apiKey;
  final String model;

  CasualEvaluationService({
    required this.apiKey,
    this.model = 'gemini-2.5-flash-lite',
  });

  Future<FluencyEvaluationResult> evaluateUserFluency({
    required String domain,
    required Uint8List userWavBytes,
    required List<ChatTurnTranscript> transcripts,
  }) async {
    final transcriptDialogue = transcripts
        .map((t) => '${t.isUser ? "User" : "AI Partner"}: ${t.text}')
        .join('\n');

    final userOnlyTranscript = transcripts
        .where((t) => t.isUser)
        .map((t) => '- ${t.text}')
        .join('\n');

    final prompt = '''
You are an expert IELTS Speaking examiner evaluating a learner's spoken English fluency.
Topic/Domain: $domain

Below is the conversation transcript for context:
$transcriptDialogue

User's transcribed speech:
$userOnlyTranscript

Attached is the isolated audio recording of ONLY the user's spoken turns.
Listen carefully to the user's actual audio (pacing, pauses, hesitations, filler words, intonation, and pronunciation) alongside their transcribed grammar and vocabulary.

Return a JSON object matching this exact schema:
{
  "overallScore": <integer 0-100>,
  "estimatedIeltsBand": <number 1.0-9.0 in 0.5 increments>,
  "fluencyAndCoherenceScore": <integer 0-100>,
  "lexicalResourceScore": <integer 0-100>,
  "grammaticalRangeScore": <integer 0-100>,
  "pronunciationScore": <integer 0-100>,
  "pacingAndHesitationFeedback": "<2-3 sentences specifically commenting on speech rate, pauses, filler words, and natural flow heard in the audio>",
  "overallFeedback": "<2-3 sentences summarizing overall speaking performance>",
  "strengths": ["<strength 1>", "<strength 2>"],
  "improvements": ["<actionable tip 1>", "<actionable tip 2>"]
}
''';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );

    final parts = <Map<String, dynamic>>[
      {'text': prompt},
    ];

    // Attach user audio if non-empty (greater than 44-byte WAV header)
    if (userWavBytes.length > 44) {
      parts.add({
        'inlineData': {
          'mimeType': 'audio/wav',
          'data': base64Encode(userWavBytes),
        },
      });
    }

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {'role': 'user', 'parts': parts}
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'temperature': 0.3,
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Evaluation failed (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawJsonText = decoded['candidates'][0]['content']['parts'][0]['text']
        as String;

    return FluencyEvaluationResult.fromJson(
      jsonDecode(rawJsonText) as Map<String, dynamic>,
    );
  }
}