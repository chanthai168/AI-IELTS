import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myfirstapp/feature/listening_reading/service/gemini_client.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_lesson.dart';
import 'package:myfirstapp/feature/new_phrase/service/phrase_content_service.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_database.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_repository.dart';

void main() {
  late PhraseLearningDatabase database;
  late PhraseLearningRepository repository;

  setUp(() {
    database = PhraseLearningDatabase(executor: NativeDatabase.memory());
    repository = PhraseLearningRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('generates exactly three examples and retries saved targets', () async {
    await repository.record(
      lesson: _lesson('break the ice'),
      status: PhraseLearningStatus.known,
    );

    final requests = <String>[];
    final responses = [
      _lessonJson(term: 'BREAK THE ICE'),
      _lessonJson(term: 'get along'),
    ];
    final client = MockClient((request) async {
      final requestBody = jsonDecode(request.body) as Map<String, dynamic>;
      final contents = requestBody['contents'] as List<dynamic>;
      final parts =
          (contents.single as Map<String, dynamic>)['parts'] as List<dynamic>;
      requests.add((parts.single as Map<String, dynamic>)['text'] as String);
      return _geminiResponse(responses.removeAt(0));
    });

    final service = PhraseContentService(
      geminiClient: GeminiJsonClient(apiKey: 'test-key', httpClient: client),
      learningRepository: repository,
    );
    final lesson = await service.generateLesson(
      category: PhraseCategory.vocabulary,
      level: 'B2',
      domain: 'Everyday English',
    );

    expect(lesson.term, 'get along');
    expect(lesson.examples, hasLength(3));
    expect(requests, hasLength(2));
    expect(requests.last, contains('break the ice'));
    expect(requests.last, contains('already saved'));
  });

  test(
    'learned items are optional example context, not required content',
    () async {
      await repository.record(
        lesson: _lesson('stumble upon'),
        status: PhraseLearningStatus.learned,
      );

      String? prompt;
      String? systemInstruction;
      final client = MockClient((request) async {
        final requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        final instruction =
            requestBody['systemInstruction'] as Map<String, dynamic>;
        final instructionParts = instruction['parts'] as List<dynamic>;
        systemInstruction =
            (instructionParts.single as Map<String, dynamic>)['text'] as String;
        final contents = requestBody['contents'] as List<dynamic>;
        final parts =
            (contents.single as Map<String, dynamic>)['parts'] as List<dynamic>;
        prompt = (parts.single as Map<String, dynamic>)['text'] as String;
        return _geminiResponse(_lessonJson(term: 'carry out'));
      });

      final service = PhraseContentService(
        geminiClient: GeminiJsonClient(apiKey: 'test-key', httpClient: client),
        learningRepository: repository,
      );
      final lesson = await service.generateLesson(
        category: PhraseCategory.phrasalVerb,
        level: 'C1',
        domain: 'Business & Workplace',
      );

      expect(lesson.domain, 'Business & Workplace');
      expect(prompt, contains('stumble upon'));
      expect(prompt, contains('Domain: Business & Workplace'));
      expect(systemInstruction, contains('optional'));
      expect(
        systemInstruction,
        contains(
          'Make the target, definition, usage guidance, and examples relevant to the requested domain.',
        ),
      );
    },
  );

  test(
    'records shown targets and rejects them on the next generation',
    () async {
      final responses = [
        _lessonJson(term: 'mitigate'),
        _lessonJson(term: 'MITIGATE'),
        _lessonJson(term: 'reduce'),
      ];
      final prompts = <String>[];
      final client = MockClient((request) async {
        final requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        final contents = requestBody['contents'] as List<dynamic>;
        final parts =
            (contents.single as Map<String, dynamic>)['parts'] as List<dynamic>;
        prompts.add((parts.single as Map<String, dynamic>)['text'] as String);
        return _geminiResponse(responses.removeAt(0));
      });
      final service = PhraseContentService(
        geminiClient: GeminiJsonClient(apiKey: 'test-key', httpClient: client),
        learningRepository: repository,
      );

      final firstLesson = await service.generateLesson(
        category: PhraseCategory.vocabulary,
        level: 'B2',
        domain: 'Everyday English',
      );
      final seenItem = (await repository.excludedTargets()).single;
      final nextLesson = await service.generateLesson(
        category: PhraseCategory.vocabulary,
        level: 'B2',
        domain: 'Everyday English',
      );

      expect(firstLesson.term, 'mitigate');
      expect(seenItem.status, PhraseLearningStatus.seen.storageKey);
      expect(prompts[1], contains('mitigate'));
      expect(nextLesson.term, 'reduce');
      expect(await repository.excludedTargets(), hasLength(2));
      expect(await repository.learnedItems(), isEmpty);
    },
  );

  test('retries malformed Gemini JSON', () async {
    final responses = [
      _geminiResponseText('not json'),
      _geminiResponse(_lessonJson(term: 'get along')),
    ];
    var requestCount = 0;
    final client = MockClient((_) async {
      requestCount++;
      return responses.removeAt(0);
    });
    final service = PhraseContentService(
      geminiClient: GeminiJsonClient(apiKey: 'test-key', httpClient: client),
      learningRepository: repository,
    );

    final lesson = await service.generateLesson(
      category: PhraseCategory.phrasalVerb,
      level: 'B2',
      domain: 'Everyday English',
    );

    expect(lesson.term, 'get along');
    expect(requestCount, 2);
  });

  test('rejects unsupported levels before making a request', () async {
    final client = MockClient((_) async {
      fail('Gemini must not be called for an unsupported level.');
    });
    final service = PhraseContentService(
      geminiClient: GeminiJsonClient(apiKey: 'test-key', httpClient: client),
      learningRepository: repository,
    );

    await expectLater(
      service.generateLesson(
        category: PhraseCategory.idiom,
        level: 'A2',
        domain: 'Everyday English',
      ),
      throwsArgumentError,
    );
  });
}

PhraseLesson _lesson(String term) {
  return PhraseLesson(
    category: PhraseCategory.idiom,
    level: 'B2',
    domain: 'Everyday English',
    term: term,
    meaning: 'A clear meaning.',
    usagePattern: 'verb + object',
    usageNote: 'Used in a natural context.',
    examples: _examples,
  );
}

Map<String, dynamic> _lessonJson({required String term}) => {
  'term': term,
  'meaning': 'To have a good relationship.',
  'usage_pattern': 'get along with + person',
  'usage_note': 'Common in informal conversation.',
  'examples': [
    {
      'text': 'They get along with their neighbors.',
      'pattern': 'get along with + noun',
    },
    {
      'text': 'Do you get along with your manager?',
      'pattern': 'get along with + noun',
    },
    {
      'text': 'We got along well at university.',
      'pattern': 'get along + adverb',
    },
  ],
};

const _examples = [
  PhraseExample(text: 'Example one.', pattern: 'subject + verb'),
  PhraseExample(text: 'Example two.', pattern: 'subject + verb'),
  PhraseExample(text: 'Example three.', pattern: 'subject + verb'),
];

http.Response _geminiResponse(Map<String, dynamic> lesson) => http.Response(
  jsonEncode({
    'candidates': [
      {
        'content': {
          'parts': [
            {'text': jsonEncode(lesson)},
          ],
        },
      },
    ],
  }),
  200,
);

http.Response _geminiResponseText(String text) => http.Response(
  jsonEncode({
    'candidates': [
      {
        'content': {
          'parts': [
            {'text': text},
          ],
        },
      },
    ],
  }),
  200,
);
