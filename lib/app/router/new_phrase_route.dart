import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/feature/listening_reading/service/gemini_client.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/service/cartesia_tts_service.dart';
import 'package:myfirstapp/feature/new_phrase/service/phrase_content_service.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_database.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_repository.dart';
import 'package:myfirstapp/feature/new_phrase/view/new_phrase_screen.dart';
import 'package:myfirstapp/feature/new_phrase/view/phrase_summary_screen.dart';
import 'package:myfirstapp/feature/new_phrase/view/phrase_lesson_screen.dart';
import 'package:myfirstapp/feature/new_phrase/viewmodel/phrase_lesson_view_model.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_audio_player_service.dart';
import 'package:provider/provider.dart';

List<GoRoute> newPhraseRoutes() => [
  GoRoute(
    path: '/new-phrase',
    name: 'new-phrase',
    pageBuilder: (context, state) => slidePage(
      state: state,
      from: SlideFrom.bottom,
      child: PhraseSummaryScreen(
        repository: PhraseLearningRepository(
          context.read<PhraseLearningDatabase>(),
        ),
      ),
      curve: Curves.linearToEaseOut,
      duration: const Duration(milliseconds: 350),
    ),
  ),
  GoRoute(
    path: '/new-phrase/start',
    name: 'new-phrase-start',
    pageBuilder: (context, state) => slidePage(
      state: state,
      from: SlideFrom.bottom,
      child: const NewPhraseScreen(),
      curve: Curves.linearToEaseOut,
      duration: const Duration(milliseconds: 350),
    ),
  ),
  GoRoute(
    path: '/new-phrase/lesson',
    name: 'new-phrase-lesson',
    pageBuilder: (context, state) {
      final query = state.uri.queryParameters;
      final categoryKey = query['category'];
      PhraseCategory? category;
      for (final item in PhraseCategory.values) {
        if (item.storageKey == categoryKey) {
          category = item;
          break;
        }
      }

      final level = query['level'];
      final domain = query['domain'] ?? PhraseContentService.defaultDomain;
      if (category == null ||
          level == null ||
          !PhraseContentService.supportedLevels.contains(level) ||
          !PhraseContentService.availableDomains.contains(domain)) {
        return slidePage(
          state: state,
          from: SlideFrom.bottom,
          child: const _InvalidPhraseRouteScreen(),
          curve: Curves.linearToEaseOut,
          duration: const Duration(milliseconds: 350),
        );
      }

      final settings = context.read<AppSettings>();
      final database = context.read<PhraseLearningDatabase>();
      return slidePage(
        state: state,
        from: SlideFrom.bottom,
        curve: Curves.linearToEaseOut,
        duration: const Duration(milliseconds: 350),
        child: ChangeNotifierProvider(
          create: (_) => PhraseLessonViewModel(
            category: category!,
            level: level,
            domain: domain,
            contentService: PhraseContentService(
              geminiClient: GeminiJsonClient(
                apiKey: settings.apiKey,
                model: settings.model,
              ),
              learningRepository: PhraseLearningRepository(database),
            ),
            learningRepository: PhraseLearningRepository(database),
            ttsService: CartesiaTtsService(settings: settings),
            player: TtsAudioPlayer(),
          ),
          child: const PhraseLessonScreen(),
        ),
      );
    },
  ),
];

class _InvalidPhraseRouteScreen extends StatelessWidget {
  const _InvalidPhraseRouteScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New Phrase')),
    body: const Center(
      child: Text('That phrase lesson link is invalid. Please choose again.'),
    ),
  );
}
