import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:myfirstapp/feature/shadowing/service/batch_accuracy_service.dart';
import 'package:myfirstapp/feature/shadowing/service/gemini_speaker_service.dart';
import 'package:myfirstapp/feature/shadowing/service/shadowing_session_service.dart';
import 'package:myfirstapp/feature/shadowing/service/transcription_service.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_audio_player_service.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_service.dart';
import 'package:myfirstapp/feature/shadowing/viewmodel/voice_view_model.dart';
import 'package:myfirstapp/feature/shadowing/widget/domain_shadowing_screen.dart';
import 'package:provider/provider.dart';

GoRoute shadowingRoute() {
  return GoRoute(
    path: "/shadowing/practice",
    name: "/shadowing/practice",
    pageBuilder: (context, state) {
      final AppSettings settings = context.read<AppSettings>();

      final domain = state.uri.queryParameters['domain'] ?? "everyday casual & social English conversation";
      final level = state.uri.queryParameters['level'] ?? "Upper-Intermediate";
      final int turn = int.tryParse(state.uri.queryParameters['turn'] ?? '') ?? 3;

      return slidePage(
        state: state,
        from: SlideFrom.bottom,
        curve: Curves.linearToEaseOut,
        duration: const Duration(milliseconds: 400),
        
        child: ChangeNotifierProvider<VoiceViewModel>(
          create: (_) => VoiceViewModel(
            
            speakerService: GeminiSpeakerService(
              settings: settings,
              domain: domain,
              proficiencyLevel: level,
            ),
            
            sessionService: ShadowingSessionService(batchSize: turn),
      
            accuracyService: BatchAccuracyService(setting: settings),

            transcriber: TranscriptionService(settings: settings),

            ttsService: GeminiTtsService(settings: settings),

            player: TtsAudioPlayer()
          ),

          child: DomainShadowingScreen(domain: domain,level: level,),
        ),
      );
    },
  );
}