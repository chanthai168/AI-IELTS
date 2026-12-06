import 'package:myfirstapp/feature/listening/model/listening_models.dart';
import 'package:myfirstapp/feature/listening/service/gemini_client.dart';

class ListeningContentService {
  final GeminiJsonClient _client;

  ListeningContentService({
    required String apiKey,
    String model = 'gemini-3.1-flash-lite',
  }) : _client = GeminiJsonClient(apiKey: apiKey, model: model);

  Future<ListeningContent> generateContent({
    required String domain,
    required String level,
  }) async {
    const systemPrompt = '''
You are an English listening content creator.
Generate a natural, coherent spoken passage or monologue tailored to the requested domain and CEFR/proficiency level.
Return ONLY valid JSON with this exact schema:
{
  "title": "Short engaging title",
  "lines": [
    "Sentence or line 1",
    "Sentence or line 2"
  ]
}
Rules:
- "lines" MUST contain exactly 10 lines.
- Each line should be a complete, natural spoken sentence suitable for listening comprehension.
''';

    final json = await _client.generateJson(
      systemInstruction: systemPrompt,
      userPrompt: 'Domain: $domain\nProficiency Level: $level\nGenerate 10 lines.',
      temperature: 0.8,
    );

    return ListeningContent.fromJson(json, domain: domain, level: level);
  }
}