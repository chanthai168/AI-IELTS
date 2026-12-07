import 'package:myfirstapp/feature/listening_reading/model/reading_models.dart';
import 'package:myfirstapp/feature/listening_reading/service/gemini_client.dart';

class ListeningContentService {
  /// Listening passages must stay inside this range (fed to TTS, so short).
  static const int minWords = 25;
  static const int maxWords = 40;
  static const int _maxAttempts = 3;

  final GeminiJsonClient _client;

  ListeningContentService({
    required String apiKey,
    String model = 'gemini-3.1-flash-lite',
  }) : _client = GeminiJsonClient(apiKey: apiKey, model: model);

  /// [mode] picks the system prompt.
  /// - reading   -> 10 lines (unchanged behaviour, defaults keep old callers working)
  /// - listening -> ONE 25-40 word passage, validated and retried if the model
  ///                miscounts. [taskNumber]/[totalTasks]/[previousTitles] keep the
  ///                tasks in one session varied.
  Future<ListeningContent> generateContent({
    required String domain,
    required String level,
    PracticeMode mode = PracticeMode.reading,
    int taskNumber = 1,
    int totalTasks = 1,
    List<String> previousTitles = const [],
  }) {
    return switch (mode) {
      PracticeMode.reading => _generateReading(domain: domain, level: level),
      PracticeMode.listening => _generateListening(
          domain: domain,
          level: level,
          taskNumber: taskNumber,
          totalTasks: totalTasks,
          previousTitles: previousTitles,
        ),
    };
  }

  // ---------------------------------------------------------------- reading

  Future<ListeningContent> _generateReading({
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

  // -------------------------------------------------------------- listening

  Future<ListeningContent> _generateListening({
    required String domain,
    required String level,
    required int taskNumber,
    required int totalTasks,
    required List<String> previousTitles,
  }) async {
    final systemPrompt = _listeningSystemPrompt(
      taskNumber: taskNumber,
      totalTasks: totalTasks,
      previousTitles: previousTitles,
    );

    Object? lastProblem;
    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      final json = await _client.generateJson(
        systemInstruction: systemPrompt,
        userPrompt: lastProblem == null
            ? 'Domain: $domain\nProficiency Level: $level\n'
                'Write the passage for task $taskNumber of $totalTasks.'
            : 'Domain: $domain\nProficiency Level: $level\n'
                'Write the passage for task $taskNumber of $totalTasks.\n'
                'Your previous attempt was rejected: $lastProblem '
                'Try again and stay strictly between $minWords and $maxWords words.',
        temperature: 0.8,
      );

      final content =
          ListeningContent.fromJson(json, domain: domain, level: level);
      final words = content.wordCount;

      if (words >= minWords && words <= maxWords) return content;
      lastProblem = 'It had $words words.';
    }

    throw Exception(
      'Could not generate a $minWords-$maxWords word passage. Please try again.',
    );
  }

  String _listeningSystemPrompt({
    required int taskNumber,
    required int totalTasks,
    required List<String> previousTitles,
  }) {
    final avoid = previousTitles.isEmpty
        ? ''
        : '- Earlier tasks in this session were: ${previousTitles.map((t) => '"$t"').join(', ')}. '
            'Choose a clearly different situation, speaker and vocabulary.\n';

    return '''
You write short English listening-practice scripts for a text-to-speech voice.
The learner will ONLY hear the audio and will never see the text, so it must be easy to follow by ear.
This is task $taskNumber of $totalTasks in one practice session.
Return ONLY valid JSON with this exact schema:
{
  "title": "Short title (never shown to the learner)",
  "text": "The spoken passage"
}
Rules:
- "text" MUST be between $minWords and $maxWords words (aim for about 32). Count carefully.
- 2 to 4 natural spoken sentences forming ONE coherent mini-scene or monologue.
- Match the requested domain and CEFR/proficiency level.
- Include concrete, testable details (who, what, when, where, why, a number or a reason) so comprehension questions can be asked.
- Plain spoken text only: no markdown, emojis, speaker labels, stage directions, brackets or lists.
- Write it exactly as it should be spoken aloud (spell out symbols and abbreviations).
$avoid''';
  }
}
