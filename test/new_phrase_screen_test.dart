import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myfirstapp/feature/new_phrase/view/new_phrase_screen.dart';

void main() {
  testWidgets(
    'offers B1-C2, phrase categories, and a default domain selection',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: NewPhraseScreen()));

      for (final level in ['B1', 'B2', 'C1', 'C2']) {
        expect(find.text(level), findsOneWidget);
      }
      expect(find.text('Vocabulary'), findsOneWidget);
      expect(find.text('Phrasal verb'), findsOneWidget);
      expect(find.text('Idiom'), findsOneWidget);

      await tester.tap(find.text('C2'));
      await tester.pump();
      expect(
        tester
            .widget<ChoiceChip>(
              find.ancestor(
                of: find.text('C2'),
                matching: find.byType(ChoiceChip),
              ),
            )
            .selected,
        isTrue,
      );

      final everydayDomain = find.byKey(
        const ValueKey('phrase-domain-Everyday English'),
      );
      await tester.scrollUntilVisible(
        everydayDomain,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final everydayChip = tester.widget<ChoiceChip>(everydayDomain);
      expect(everydayChip.selected, isTrue);
      expect(
        find.ancestor(of: everydayDomain, matching: find.byType(ListView)),
        findsOneWidget,
      );
    },
  );

  testWidgets('forwards the selected domain to the lesson route', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const NewPhraseScreen()),
        GoRoute(
          name: 'new-phrase-lesson',
          path: '/lesson',
          builder: (_, state) => Scaffold(
            body: Text(state.uri.queryParameters['domain'] ?? 'missing domain'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    final businessDomain = find.byKey(
      const ValueKey('phrase-domain-Business & Workplace'),
    );
    await tester.scrollUntilVisible(
      businessDomain,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(businessDomain);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Vocabulary'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Vocabulary'));
    await tester.pumpAndSettle();

    expect(find.text('Business & Workplace'), findsOneWidget);
  });
}
