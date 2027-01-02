import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_lesson.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_database.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_repository.dart';
import 'package:myfirstapp/feature/new_phrase/view/phrase_summary_screen.dart';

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

  testWidgets('shows Drift counts and starts the existing learning flow', (
    tester,
  ) async {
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
        'break the ice',
        category: PhraseCategory.idiom,
        level: 'C2',
        domain: 'Business & Workplace',
      ),
      status: PhraseLearningStatus.learned,
    );
    final router = GoRouter(
      initialLocation: '/new-phrase',
      routes: [
        GoRoute(
          path: '/new-phrase',
          builder: (_, _) => PhraseSummaryScreen(repository: repository),
        ),
        GoRoute(
          path: '/new-phrase/start',
          name: 'new-phrase-start',
          builder: (_, _) =>
              const Scaffold(body: Text('Current learning screen')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);
    expect(find.text('Phrasal verb'), findsOneWidget);
    expect(find.text('Idiom'), findsOneWidget);
    expect(find.text('B1 · 1'), findsOneWidget);
    expect(find.text('C2 · 1'), findsOneWidget);
    expect(find.text('Business & Workplace · 1'), findsOneWidget);

    final startButton = find.byKey(
      const ValueKey('phrase-summary-start-learning'),
    );
    await tester.scrollUntilVisible(
      startButton,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    expect(find.text('Current learning screen'), findsOneWidget);
  });
}

PhraseLesson _lesson(
  String term, {
  required PhraseCategory category,
  required String level,
  required String domain,
}) => PhraseLesson(
  category: category,
  level: level,
  domain: domain,
  term: term,
  meaning: 'A clear meaning.',
  usagePattern: 'A natural pattern.',
  usageNote: 'Use it naturally.',
  examples: const [
    PhraseExample(text: 'Example one.', pattern: 'subject + verb'),
    PhraseExample(text: 'Example two.', pattern: 'subject + verb'),
    PhraseExample(text: 'Example three.', pattern: 'subject + verb'),
  ],
);
