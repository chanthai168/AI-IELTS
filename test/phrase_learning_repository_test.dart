import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_lesson.dart';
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

  test('known and learned items are excluded and normalized by term', () async {
    final knownLesson = _lesson('  Take   off ');
    await repository.record(
      lesson: knownLesson,
      status: PhraseLearningStatus.known,
    );
    await repository.record(
      lesson: _lesson('take off'),
      status: PhraseLearningStatus.learned,
    );

    final excluded = await repository.excludedTargets();
    final learned = await repository.learnedItems();

    expect(excluded, hasLength(1));
    expect(excluded.single.normalizedTerm, 'take off');
    expect(excluded.single.status, PhraseLearningStatus.learned.storageKey);
    expect(learned, hasLength(1));
    expect(learned.single.term, 'take off');
  });

  test('target exclusion spans lesson categories', () async {
    await repository.record(
      lesson: _lesson('break the ice', category: PhraseCategory.idiom),
      status: PhraseLearningStatus.known,
    );

    final excluded = await repository.excludedTargets();

    expect(excluded.single.category, PhraseCategory.idiom.storageKey);
  });

  test('summary counts stored items by category, level, and domain', () async {
    await repository.record(
      lesson: _lesson(
        'get along',
        category: PhraseCategory.phrasalVerb,
        level: 'B1',
        domain: 'Everyday English',
      ),
      status: PhraseLearningStatus.seen,
    );
    await repository.record(
      lesson: _lesson(
        'look after',
        category: PhraseCategory.phrasalVerb,
        level: 'B2',
        domain: 'Business & Workplace',
      ),
      status: PhraseLearningStatus.learned,
    );
    await repository.record(
      lesson: _lesson(
        'break the ice',
        category: PhraseCategory.idiom,
        level: 'C1',
        domain: 'Business & Workplace',
      ),
      status: PhraseLearningStatus.known,
    );

    final summary = await repository.summary();

    expect(summary.totalCount, 3);
    expect(summary.categoryCounts[PhraseCategory.phrasalVerb], 2);
    expect(summary.categoryCounts[PhraseCategory.idiom], 1);
    expect(summary.categoryCounts[PhraseCategory.vocabulary], 0);
    expect(summary.levelCounts, {'B1': 1, 'B2': 1, 'C1': 1});
    expect(summary.domainCounts, {
      'Everyday English': 1,
      'Business & Workplace': 2,
    });
  });

  test('migration retains earlier learning history without a domain', () async {
    await database.close();
    database = PhraseLearningDatabase(
      executor: NativeDatabase.memory(
        setup: (database) {
          database.execute('''
            CREATE TABLE phrase_learning_items (
              category TEXT NOT NULL,
              normalized_term TEXT NOT NULL,
              term TEXT NOT NULL,
              level TEXT NOT NULL,
              meaning TEXT NOT NULL,
              usage_pattern TEXT NOT NULL,
              status TEXT NOT NULL,
              updated_at INTEGER NOT NULL,
              PRIMARY KEY (category, normalized_term)
            )
          ''');
          database.execute('''
            INSERT INTO phrase_learning_items (
              category, normalized_term, term, level, meaning,
              usage_pattern, status, updated_at
            ) VALUES (
              'vocabulary', 'adapt', 'adapt', 'B1', 'to change',
              'verb + object', 'learned', 0
            )
          ''');
          database.execute('PRAGMA user_version = 1');
        },
      ),
    );
    repository = PhraseLearningRepository(database);

    final migratedSummary = await repository.summary();

    expect(migratedSummary.totalCount, 1);
    expect(migratedSummary.categoryCounts[PhraseCategory.vocabulary], 1);
    expect(migratedSummary.domainCounts, {'Unassigned': 1});
  });
}

PhraseLesson _lesson(
  String term, {
  PhraseCategory category = PhraseCategory.phrasalVerb,
  String level = 'B2',
  String domain = 'Everyday English',
}) {
  return PhraseLesson(
    category: category,
    level: level,
    domain: domain,
    term: term,
    meaning: 'A test meaning.',
    usagePattern: 'verb + particle',
    usageNote: 'Used naturally in context.',
    examples: const [
      PhraseExample(text: 'Example one.', pattern: 'subject + verb'),
      PhraseExample(text: 'Example two.', pattern: 'subject + verb'),
      PhraseExample(text: 'Example three.', pattern: 'subject + verb'),
    ],
  );
}
