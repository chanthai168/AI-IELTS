import 'dart:convert';
import 'package:myfirstapp/feature/listening/model/listening_models.dart';
import 'package:myfirstapp/feature/listening/service/gemini_client.dart';

class ListeningEvaluationService {
  final GeminiJsonClient _client;

  ListeningEvaluationService({
    required String apiKey,
    String model = 'gemini-3.1-flash-lite',
  }) : _client = GeminiJsonClient(apiKey: apiKey, model: model);

  Future<QuizEvaluation> evaluateSession({
    required ListeningContent content,
    required List<UserQuizAnswer> sessionAnswers,
  }) async {
    const systemPrompt = '''
You are an encouraging, precise English comprehension evaluator.
Evaluate the user's quiz answers against the passage and return a score and constructive feedback.
Return ONLY valid JSON with this exact schema:
{
  "score": 75,
  "correctCount": 3,
  "totalQuestions": 4,
  "overallFeedback": "Concise 2-3 sentence summary of listening comprehension performance and what to focus on.",
  "details": [
    {
      "question": "The question asked",
      "userAnswer": "What the user picked",
      "isCorrect": true,
      "explanation": "Brief explanation referencing the passage."
    }
  ]
}
Rules:
- "score" must be an integer from 0 to 100 based on accuracy.
- Keep explanations concise, clear, and helpful for an English learner.
''';

    final payload = jsonEncode(
      sessionAnswers.map((a) => a.toJson()).toList(),
    );

    final json = await _client.generateJson(
      systemInstruction: systemPrompt,
      userPrompt: '''
Passage:
${content.fullText}

User Session Answers ({question, userAnswer}):
$payload
''',
      temperature: 0.3,
    );

    return QuizEvaluation.fromJson(json);
  }
}