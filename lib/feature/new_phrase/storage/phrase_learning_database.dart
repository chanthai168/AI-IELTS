import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'phrase_learning_database.g.dart';

class PhraseLearningItems extends Table {
  TextColumn get category => text()();
  TextColumn get normalizedTerm => text()();
  TextColumn get term => text()();
  TextColumn get level => text()();
  TextColumn get domain => text().nullable()();
  TextColumn get meaning => text()();
  TextColumn get usagePattern => text()();
  TextColumn get status => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {category, normalizedTerm};
}

@DriftDatabase(tables: [PhraseLearningItems])
class PhraseLearningDatabase extends _$PhraseLearningDatabase {
  PhraseLearningDatabase({QueryExecutor? executor})
    : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(phraseLearningItems, phraseLearningItems.domain);
      }
    },
  );
}

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'phrase_learning',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
