import 'dart:math';

import 'package:myfirstapp/feature/listening_reading/model/reading_models.dart';
import 'package:myfirstapp/feature/listening_reading/service/gemini_client.dart';

class ListeningQuizService {
  static const int _maxAttempts = 2;

  final GeminiJsonClient _client;
  final Random _random = Random();

  ListeningQuizService({
    required String apiKey,
    String model = 'gemini-3.1-flash-lite',
  }) : _client = GeminiJsonClient(apiKey: apiKey, model: model);

  /// [mode] picks the system prompt, [questionCount] the number of MCQs.
  /// Defaults reproduce the original reading behaviour (4 questions).
  Future<List<QuizQuestion>> generateQuiz({
    required ListeningContent content,
    PracticeMode mode = PracticeMode.reading,
    int questionCount = 4,
  }) async {
    final systemPrompt = switch (mode) {
      PracticeMode.reading => _readingPrompt(questionCount),
      PracticeMode.listening => _listeningPrompt(questionCount),
    };

    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      final json = await _client.generateJson(
        systemInstruction: systemPrompt,
        userPrompt:
            'Passage Title: ${content.title}\n\nPassage:\n${content.fullText}',
        temperature: 0.4,
      );

      var list = (json['questions'] as List<dynamic>? ?? [])
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList();

      if (mode == PracticeMode.reading) {
        // Original behaviour, untouched.
        if (list.isEmpty) throw Exception('Failed to generate quiz questions.');
        return list;
      }

      // Listening: validate strictly, then shuffle so the correct answer is
      // not biased toward option A/B (LLMs love index 0).
      list = list.where(_isValid).map(_shuffled).toList();
      if (list.length >= questionCount) return list.take(questionCount).toList();
    }

    throw Exception('Failed to generate valid quiz questions.');
  }

  bool _isValid(QuizQuestion q) =>
      q.question.trim().isNotEmpty &&
      q.options.length == 4 &&
      q.options.toSet().length == 4 &&
      q.correctIndex >= 0 &&
      q.correctIndex < 4;

  QuizQuestion _shuffled(QuizQuestion q) {
    final correct = q.correctAnswer;
    final options = List<String>.of(q.options)..shuffle(_random);
    return QuizQuestion(
      question: q.question,
      options: options,
      correctIndex: options.indexOf(correct),
    );
  }

  String _readingPrompt(int questionCount) => '''
You are an English comprehension test designer.
Based strictly on the provided listening passage, create $questionCount multiple-choice comprehension questions.
Return ONLY valid JSON with this exact schema:
{
  "questions": [
    {
      "question": "Question text?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 0
    }
  ]
}
Rules:
- "questions" MUST contain exactly $questionCount items.
- "options" MUST contain exactly 4 distinct choices per question.
- Only ONE option is correct, indicated by "correctIndex" (0, 1, 2, or 3).
- Test main ideas, details, and inference directly supported by the passage.
''';

  String _listeningPrompt(int questionCount) => '''
You are an English listening-comprehension test designer.
The learner HEARD the passage as audio (a short 25-40 word clip) and cannot see the text.
Create $questionCount multiple-choice questions that can be answered from the audio alone.
Return ONLY valid JSON with this exact schema:
{
  "questions": [
    {
      "question": "Question text?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 0
    }
  ]
}
Rules:
- "questions" MUST contain exactly $questionCount items.
- "options" MUST contain exactly 4 distinct, short choices (under 10 words each).
- Only ONE option is correct, indicated by "correctIndex" (0, 1, 2, or 3).
- Base every question strictly on information stated or clearly implied in the passage.
- Mix question types: at least one specific detail (who/what/when/number/reason); if there are 2 or more questions, include one main-idea or inference question.
- Wrong options must be plausible but clearly wrong according to the passage.
- Do not quote the passage word for word in the question; do not ask about spelling.
''';
}
