import 'dart:convert';

import 'package:myfirstapp/feature/listening_reading/service/gemini_client.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_lesson.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_repository.dart';

class PhraseContentService {
  PhraseContentService({
    required this.geminiClient,
    required this.learningRepository,
  });

  static const supportedLevels = ['B1', 'B2', 'C1', 'C2'];
  static const defaultDomain = 'Everyday English';
  static const availableDomains = [
    defaultDomain,
    'Business & Workplace',
    'Environment & Climate',
    'Technology & AI',
    'Education & Study',
    'Health & Lifestyle',
    'Travel & Culture',
    'Society & Media',
  ];
  static const _maxAttempts = 3;

  final GeminiJsonClient geminiClient;
  final PhraseLearningRepository learningRepository;

  Future<PhraseLesson> generateLesson({
    required PhraseCategory category,
    required String level,
    required String domain,
  }) async {
    if (!supportedLevels.contains(level)) {
      throw ArgumentError.value(level, 'level', 'Choose B1, B2, C1, or C2.');
    }
    if (!availableDomains.contains(domain)) {
      throw ArgumentError.value(
        domain,
        'domain',
        'Choose one of the available practice domains.',
      );
    }

    final excludedTargets = await learningRepository.excludedTargets();
    final excludedTerms = excludedTargets.map((item) => item.term).toSet();
    final excludedNormalized = excludedTargets
        .map((item) => item.normalizedTerm)
        .toSet();
    final learnedItems = await learningRepository.learnedItems();
    var previousRejection = '';

    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      try {
        final response = await geminiClient.generateJson(
          systemInstruction: _systemInstruction,
          userPrompt: _userPrompt(
            category: category,
            level: level,
            domain: domain,
            excludedTerms: excludedTerms,
            learnedItems: learnedItems
                .map((item) => {'term': item.term, 'meaning': item.meaning})
                .toList(),
            previousRejection: previousRejection,
          ),
          temperature: 1.5,
        );
        final lesson = _parseLesson(
          response,
          category: category,
          level: level,
          domain: domain,
        );
        final normalizedTerm = PhraseLearningRepository.normalizeTerm(
          lesson.term,
        );
        if (excludedNormalized.contains(normalizedTerm)) {
          previousRejection =
              'The target "${lesson.term}" was already saved. Choose a different target.';
          continue;
        }
        await learningRepository.record(
          lesson: lesson,
          status: PhraseLearningStatus.seen,
        );
        return lesson;
      } on FormatException catch (error) {
        previousRejection = error.message;
      }
    }

    throw StateError(
      'Could not generate a new ${category.label.toLowerCase()} lesson after '
      '$_maxAttempts attempts. $previousRejection',
    );
  }

  static const _systemInstruction = '''
You create accurate, natural English-learning lessons tailored to the requested domain.
Return only valid JSON with this shape:
{
  "term": "the target word or phrase",
  "meaning": "a clear learner-friendly definition",
  "usage_pattern": "a concise reusable grammatical pattern",
  "usage_note": "how and when people naturally use it",
  "examples": [
    {"text": "a natural complete sentence", "pattern": "the pattern used"},
    {"text": "a natural complete sentence", "pattern": "the pattern used"},
    {"text": "a natural complete sentence", "pattern": "the pattern used"}
  ]
}
Rules:
- Make the target, definition, usage guidance, and examples relevant to the requested domain.
- Only pick terms that people actually say in that domain today.
- Frequency filter: Strictly choose high-frequency vocabulary, phrasal verbs, or modern expressions (think Oxford 3000/5000 or common spoken chunks). Avoid rare, literary, archaic, or overly formal words (e.g., avoid words like "commence", "utilize", "ubiquitous", "plethora").
- No cliché idioms: Never pick outdated or textbook idioms (e.g., no "raining cats and dogs", "piece of cake", "once in a blue moon", "bite the bullet", "burn the midnight oil", "break a leg").
- Match the requested CEFR level and requested category.
- Provide exactly three distinct, natural example sentences written like real spoken English (use contractions like "I'm", "don't", "it's" where natural).
- Explain the term's real meaning and its correct grammar/collocations.
- Do not use any excluded item as the new target.
- Previously learned items are optional context for examples only. Use one only if
  it fits the sentence naturally and correctly; it is better to use none than to
  force an awkward sentence. Do not mention this instruction in the lesson.
- Do not invent usage, definitions, or examples that are unnatural.
''';

  String _userPrompt({
    required PhraseCategory category,
    required String level,
    required String domain,
    required Set<String> excludedTerms,
    required List<Map<String, String>> learnedItems,
    required String previousRejection,
  }) {
    final retryInstruction = previousRejection.isEmpty
        ? ''
        : '\nYour previous response was rejected: $previousRejection Generate a corrected lesson.';
    return '''
Category: ${category.label}
CEFR level: $level
Domain: $domain
Already known or learned target terms to avoid: ${jsonEncode(excludedTerms.toList())}
Previously learned items that may be used in examples only when natural: ${jsonEncode(learnedItems)}
$retryInstruction
''';
  }

  PhraseLesson _parseLesson(
    Map<String, dynamic> json, {
    required PhraseCategory category,
    required String level,
    required String domain,
  }) {
    final examplesJson = json['examples'];
    if (examplesJson is! List || examplesJson.length != 3) {
      throw const FormatException(
        'The response must include exactly three examples.',
      );
    }

    final examples = <PhraseExample>[];
    for (final example in examplesJson) {
      if (example is! Map<String, dynamic>) {
        throw const FormatException('An example was not an object.');
      }
      examples.add(
        PhraseExample(
          text: _requiredString(example, 'text'),
          pattern: _requiredString(example, 'pattern'),
        ),
      );
    }
    if (examples
            .map(
              (example) => PhraseLearningRepository.normalizeTerm(example.text),
            )
            .toSet()
            .length !=
        examples.length) {
      throw const FormatException('The examples must be distinct.');
    }

    return PhraseLesson(
      category: category,
      level: level,
      domain: domain,
      term: _requiredString(json, 'term'),
      meaning: _requiredString(json, 'meaning'),
      usagePattern: _requiredString(json, 'usage_pattern'),
      usageNote: _requiredString(json, 'usage_note'),
      examples: examples,
    );
  }

  String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('The response is missing a non-empty "$key".');
    }
    return value.trim();
  }
}
