import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/common/gemini_key.dart';
import 'package:myfirstapp/feature/listening_reading/service/content_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_audio_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_evaluation_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_quiz_service.dart';
import 'package:myfirstapp/feature/listening_reading/view/domain_reading_screen.dart';
import 'package:myfirstapp/feature/listening_reading/view/listening_task_screen.dart';
import 'package:myfirstapp/feature/listening_reading/viewmodel/listening_task_view_model.dart';
import 'package:myfirstapp/feature/listening_reading/viewmodel/listening_view_model.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:provider/provider.dart';

GoRoute readingSessionRoute() {
  return GoRoute(
    path: '/listening/session',
    name: 'listening-session',
    pageBuilder: (context, state) {
      final settings = context.read<AppSettings>();
      final domain = state.uri.queryParameters['domain'] ?? 'Technology';
      final level =
      state.uri.queryParameters['level'] ?? 'Upper-Intermediate';

      return slidePage(
        state: state,
        from: SlideFrom.bottom,
        curve: Curves.linearToEaseOut,
        duration: const Duration(milliseconds: 400),
        child: ChangeNotifierProvider<ListeningViewModel>(
          create: (_) => ListeningViewModel(
            domain: domain,
            level: level,
            contentService: ListeningContentService(
              apiKey: settings.apiKey,
              model: settings.model,
            ),
            quizService: ListeningQuizService(
              apiKey: settings.apiKey,
              model: settings.model,
            ),
            evaluationService: ListeningEvaluationService(
              apiKey: settings.apiKey,
              model: settings.model,
            ),
          ),
          child: DomainListeningScreen(domain: domain, level: level),
        ),
      );
    },
  );
}

GoRoute listeningSessionRoute(){
  return 
  GoRoute(
    path: '/listening/practice',
    builder: (context, state) {
      final settings = context.read<AppSettings>();
      final q = state.uri.queryParameters;
      final domain = q['domain'] ?? 'Everyday English';
      final level = q['level'] ?? 'Upper-Intermediate';
      final tasks = (int.tryParse(q['tasks'] ?? '') ?? 5).clamp(1, 20);

      return ChangeNotifierProvider(
        create: (_) => ListeningTaskViewModel(
          domain: domain,
          level: level,
          totalTasks: tasks,
          contentService: ListeningContentService(
            apiKey: settings.apiKey,
            model: settings.model
            ),
          quizService: ListeningQuizService(
            apiKey: settings.apiKey,
            model: settings.model
            ),
          evaluationService: ListeningEvaluationService(
            apiKey: settings.apiKey,
            model: settings.evaluationModel
            ),
          audioService: ListeningAudioService(settings: settings),
        ),
        child: ListeningTaskScreen(domain: domain, level: level),
      );
    },
  );

}