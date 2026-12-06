import 'package:myfirstapp/feature/listening/model/listening_models.dart';
import 'package:myfirstapp/feature/listening/service/gemini_client.dart';

class ListeningQuizService {
  final GeminiJsonClient _client;

  ListeningQuizService({
    required String apiKey,
    String model = 'gemini-3.1-flash-lite',
  }) : _client = GeminiJsonClient(apiKey: apiKey, model: model);

  Future<List<QuizQuestion>> generateQuiz({
    required ListeningContent content,
  }) async {
    const systemPrompt = '''
You are an English comprehension test designer.
Based strictly on the provided listening passage, create 4 multiple-choice comprehension questions.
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
- "questions" MUST contain exactly 4 items.
- "options" MUST contain exactly 4 distinct choices per question.
- Only ONE option is correct, indicated by "correctIndex" (0, 1, 2, or 3).
- Test main ideas, details, and inference directly supported by the passage.
''';

    final json = await _client.generateJson(
      systemInstruction: systemPrompt,
      userPrompt: 'Passage Title: ${content.title}\n\nPassage:\n${content.fullText}',
      temperature: 0.4,
    );

    final list = (json['questions'] as List<dynamic>? ?? [])
        .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
        .toList();

    if (list.isEmpty) {
      throw Exception('Failed to generate quiz questions.');
    }
    return list;
  }
}