import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/common/gemini_key.dart';
import 'package:myfirstapp/feature/shadowing/service/batch_accuracy_service.dart';
import 'package:myfirstapp/feature/shadowing/service/gemini_speaker_service.dart';
import 'package:myfirstapp/feature/shadowing/service/shadowing_session_service.dart';
import 'package:myfirstapp/feature/shadowing/viewmodel/voice_view_model.dart';
import 'package:myfirstapp/feature/shadowing/widget/domain_shadowing_screen.dart';
import 'package:provider/provider.dart';

GoRoute shadowingRoute({
  required String path,
  required String name,
  required String defaultDomain,
  String defaultLevel = 'upper-intermediate (B2)',
}) {
  return GoRoute(
    path: path,
    name: name,
    pageBuilder: (context, state) {
      final apiKey = GeminiKey.geminiKey;
      final domain = state.uri.queryParameters['domain'] ?? defaultDomain;
      final level = state.uri.queryParameters['level'] ?? defaultLevel;
      final int turn = int.tryParse(state.uri.queryParameters['turn'] ?? '') ?? 3;
      return slidePage(
        state: state,
        from: SlideFrom.bottom,
        curve: Curves.linearToEaseOut,
        duration: const Duration(milliseconds: 500),
        
        child: ChangeNotifierProvider<VoiceViewModel>(
          create: (_) => VoiceViewModel(
            
            speakerService: GeminiSpeakerService(
              apiKey: apiKey,
              model: 'gemini-3.1-flash-lite',
              domain: domain,
              proficiencyLevel: level,
            ),
            
            sessionService: ShadowingSessionService(batchSize: turn),
            
            accuracyService: BatchAccuracyService(
              apiKey: apiKey,
              model: 'gemini-3.1-flash-lite',
            ),
          ),
          child: DomainShadowingScreen(domain: domain,level: level,),
        ),
      );
    },
  );
}