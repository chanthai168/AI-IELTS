import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'shadowing_session_service.dart';

class TurnEvaluation {
  final int turn;
  final String target;
  final String spoken;
  final int score; // 0 to 100
  final String feedback;

  TurnEvaluation({
    required this.turn,
    required this.target,
    required this.spoken,
    required this.score,
    required this.feedback,
  });

  factory TurnEvaluation.fromJson(Map<String, dynamic> json) => TurnEvaluation(
        turn: json['turn'] as int? ?? 0,
        target: json['target'] as String? ?? '',
        spoken: json['spoken'] as String? ?? '',
        score: (json['score'] as num?)?.round() ?? 0,
        feedback: json['feedback'] as String? ?? '',
      );
}

class BatchEvaluationResult {
  final double overallScore;
  final String summary;
  final List<TurnEvaluation> results;

  BatchEvaluationResult({
    required this.overallScore,
    required this.summary,
    required this.results,
  });

  factory BatchEvaluationResult.fromJson(Map<String, dynamic> json) {
    final list = (json['results'] as List<dynamic>? ?? [])
        .map((e) => TurnEvaluation.fromJson(e as Map<String, dynamic>))
        .toList();

    return BatchEvaluationResult(
      overallScore: (json['overall_score'] as num?)?.toDouble() ?? 0.0,
      summary: json['summary'] as String? ?? '',
      results: list,
    );
  }
}

class BatchAccuracyService {
  final AppSettings _setting;

  BatchAccuracyService({
    required this._setting,
  });



  static const String _systemPrompt = '''
You are an English speaking coach evaluating upper-intermediate (B2) project presentation shadowing practice.
Compare each item's "spoken" transcript against its "target" sentence for meaning, key words, and natural phrasing (ignore minor punctuation or capitalization differences).
Return ONLY valid JSON matching this exact structure:
{
  "overall_score": 0,
  "summary": "Short overall takeaway across all turns.",
}
''';

  Future<BatchEvaluationResult> evaluateTurns(List<ShadowingTurn> turns) async {
    if (turns.isEmpty) {
      throw ArgumentError('Cannot evaluate an empty list of turns.');
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/${_setting.model}:generateContent?key=${_setting.apiKey}',
    );

    final turnsPayload = turns.map((t) => t.toJson()).toList();

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': _systemPrompt}
        ]
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'text': 'Evaluate these shadowing turns:\n${jsonEncode(turnsPayload)}'
            }
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.2,
        'responseMimeType': 'application/json',
      },
    });

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini evaluation error (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('No evaluation returned from Gemini.');
    }

    final rawJsonText = (candidates.first['content']['parts'] as List<dynamic>)
        .map((part) => part['text'] ?? '')
        .join('')
        .trim();

    final parsed = jsonDecode(rawJsonText) as Map<String, dynamic>;
    return BatchEvaluationResult.fromJson(parsed);
  }
}