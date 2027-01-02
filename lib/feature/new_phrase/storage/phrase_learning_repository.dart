import 'package:drift/drift.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_lesson.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_database.dart';

enum PhraseLearningStatus {
  seen('seen'),
  known('known'),
  learned('learned');

  const PhraseLearningStatus(this.storageKey);

  final String storageKey;
}

class PhraseLearningRepository {
  const PhraseLearningRepository(this._database);

  final PhraseLearningDatabase _database;

  Future<void> record({
    required PhraseLesson lesson,
    required PhraseLearningStatus status,
  }) async {
    final normalizedTerm = normalizeTerm(lesson.term);
    if (normalizedTerm.isEmpty) {
      throw ArgumentError.value(
        lesson.term,
        'lesson.term',
        'Must not be empty.',
      );
    }

    await _database
        .into(_database.phraseLearningItems)
        .insertOnConflictUpdate(
          PhraseLearningItemsCompanion.insert(
            category: lesson.category.storageKey,
            normalizedTerm: normalizedTerm,
            term: lesson.term.trim(),
            level: lesson.level,
            domain: Value(lesson.domain),
            meaning: lesson.meaning,
            usagePattern: lesson.usagePattern,
            status: status.storageKey,
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<List<PhraseLearningItem>> excludedTargets() {
    return (_database.select(
      _database.phraseLearningItems,
    )..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])).get();
  }

  Future<List<PhraseLearningItem>> learnedItems({int limit = 30}) {
    if (limit < 1) {
      throw ArgumentError.value(limit, 'limit', 'Must be greater than zero.');
    }
    return (_database.select(_database.phraseLearningItems)
          ..where(
            (row) => row.status.equals(PhraseLearningStatus.learned.storageKey),
          )
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
          ..limit(limit))
        .get();
  }

  Future<List<PhraseLearningItem>> history() {
    return (_database.select(
      _database.phraseLearningItems,
    )..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])).get();
  }

  Future<PhraseLearningSummary> summary() async {
    final rows = await _database
        .customSelect(
          'SELECT category, level, domain, COUNT(*) AS item_count '
          'FROM phrase_learning_items GROUP BY category, level, domain',
          readsFrom: {_database.phraseLearningItems},
        )
        .get();
    final categoryCounts = {for (final item in PhraseCategory.values) item: 0};
    final levelCounts = <String, int>{};
    final domainCounts = <String, int>{};
    var totalCount = 0;

    for (final row in rows) {
      final categoryKey = row.read<String>('category');
      final category = PhraseCategory.values.firstWhere(
        (item) => item.storageKey == categoryKey,
        orElse: () => throw StateError(
          'Unknown phrase category in learning history: $categoryKey',
        ),
      );
      final level = row.read<String>('level');
      final domain = row.readNullable<String>('domain') ?? 'Unassigned';
      final count = row.read<int>('item_count');
      categoryCounts.update(category, (value) => value + count);
      levelCounts.update(
        level,
        (value) => value + count,
        ifAbsent: () => count,
      );
      domainCounts.update(
        domain,
        (value) => value + count,
        ifAbsent: () => count,
      );
      totalCount += count;
    }

    return PhraseLearningSummary(
      totalCount: totalCount,
      categoryCounts: Map.unmodifiable(categoryCounts),
      levelCounts: Map.unmodifiable(levelCounts),
      domainCounts: Map.unmodifiable(domainCounts),
    );
  }

  static String normalizeTerm(String term) =>
      term.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

class PhraseLearningSummary {
  const PhraseLearningSummary({
    required this.totalCount,
    required this.categoryCounts,
    required this.levelCounts,
    required this.domainCounts,
  });

  final int totalCount;
  final Map<PhraseCategory, int> categoryCounts;
  final Map<String, int> levelCounts;
  final Map<String, int> domainCounts;
}
