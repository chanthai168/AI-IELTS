import 'dart:convert';
import 'package:myfirstapp/feature/listening_reading/model/reading_models.dart';
import 'package:myfirstapp/feature/listening_reading/service/gemini_client.dart';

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

  /// Listening mode: evaluates ALL finished tasks in one request.
  ///
  /// Correctness is already known locally (we hold the correct index), so the
  /// score and per-question verdict are computed in Dart and never delegated
  /// to the model. The model only supplies the human part: per-question
  /// explanations and the overall coaching feedback.
  Future<QuizEvaluation> evaluateListeningSession({
    required String domain,
    required String level,
    required List<ListeningTaskResult> tasks,
  }) async {
    final totalQuestions = tasks.fold<int>(0, (sum, t) => sum + t.questions.length);
    final correctCount = tasks.fold<int>(0, (sum, t) => sum + t.correctCount);

    final systemPrompt = '''
You are an encouraging, precise English LISTENING coach.
The learner completed ${tasks.length} short listening tasks (domain: $domain, level: $level).
For each task they heard ONLY audio of the transcript and then answered multiple-choice questions.
Each answer already has a verified "isCorrect" value. Do not change it.
Return ONLY valid JSON with this exact schema:
{
  "overallFeedback": "3-4 sentence summary of listening performance: strengths, the kinds of detail they missed (e.g. numbers, times, reasons, inference), and one concrete tip.",
  "details": [
    { "explanation": "1-2 sentences referencing the transcript." }
  ]
}
Rules:
- "details" MUST contain exactly $totalQuestions items, one per question, in the same order as the input (task 1 question 1, task 1 question 2, ..., task 2 question 1, ...).
- For a wrong answer, explain what the speaker actually said and which words to listen for.
- For a correct answer, briefly confirm the key words that gave it away.
- Keep language simple and helpful for an English learner.
''';

    final payload = jsonEncode({
      'tasks': [
        for (var t = 0; t < tasks.length; t++)
          {
            'task': t + 1,
            'transcript': tasks[t].content.fullText,
            'questions': [
              for (var q = 0; q < tasks[t].questions.length; q++)
                {
                  'question': tasks[t].questions[q].question,
                  'userAnswer': tasks[t].userAnswerAt(q),
                  'correctAnswer': tasks[t].questions[q].correctAnswer,
                  'isCorrect': tasks[t].isCorrectAt(q),
                },
            ],
          },
      ],
    });

    final json = await _client.generateJson(
      systemInstruction: systemPrompt,
      userPrompt: 'Session data:\n$payload',
      temperature: 0.3,
    );

    final aiDetails = (json['details'] as List<dynamic>? ?? []);
    final details = <QuestionFeedback>[];
    var flat = 0;
    for (final task in tasks) {
      for (var q = 0; q < task.questions.length; q++) {
        final ai = flat < aiDetails.length ? aiDetails[flat] : null;
        details.add(
          QuestionFeedback(
            question: task.questions[q].question,
            userAnswer: task.userAnswerAt(q),
            isCorrect: task.isCorrectAt(q),
            explanation: ai is Map ? (ai['explanation']?.toString() ?? '') : '',
          ),
        );
        flat++;
      }
    }

    return QuizEvaluation(
      score: totalQuestions == 0 ? 0 : (correctCount * 100 / totalQuestions).round(),
      correctCount: correctCount,
      totalQuestions: totalQuestions,
      overallFeedback: (json['overallFeedback'] as String?) ?? '',
      details: details,
    );
  }
}
