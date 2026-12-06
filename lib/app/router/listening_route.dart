import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/common/gemini_key.dart';
import 'package:myfirstapp/feature/listening/service/listening_content_service.dart';
import 'package:myfirstapp/feature/listening/service/listening_evaluation_service.dart';
import 'package:myfirstapp/feature/listening/service/listening_quiz_service.dart';
import 'package:myfirstapp/feature/listening/view/domain_listening_screen.dart';
import 'package:myfirstapp/feature/listening/viewmodel/listening_view_model.dart';
import 'package:provider/provider.dart';

GoRoute listeningSessionRoute() {
  return GoRoute(
    path: '/listening/session',
    name: 'listening-session',
    pageBuilder: (context, state) {
      final apiKey = GeminiKey.geminiKey;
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
              apiKey: apiKey,
              model: 'gemini-3.1-flash-lite',
            ),
            quizService: ListeningQuizService(
              apiKey: apiKey,
              model: 'gemini-3.1-flash-lite',
            ),
            evaluationService: ListeningEvaluationService(
              apiKey: apiKey,
              model: 'gemini-3.1-flash-lite',
            ),
          ),
          child: DomainListeningScreen(domain: domain, level: level),
        ),
      );
    },
  );
}