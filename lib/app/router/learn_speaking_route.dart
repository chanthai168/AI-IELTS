import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/feature/speech_to_speech/service/casual_evaluation_service.dart';
import 'package:myfirstapp/feature/speech_to_speech/service/casual_live_audio_service.dart';
import 'package:myfirstapp/feature/speech_to_speech/view/learn_speaking_chart_screen.dart';
import 'package:myfirstapp/feature/speech_to_speech/viewmodel/learn_speaking_chat_view_model.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:provider/provider.dart';

GoRoute learnSpeakingRoute() {
    return GoRoute(
      path: '/learn-speaking',
      pageBuilder: (context, state) {
        final settings = context.read<AppSettings>();
        return slidePage(
          state: state,
          from: SlideFrom.bottom,
          curve: Curves.linearToEaseOut,
          duration: const Duration(milliseconds: 400),
          
          child:ChangeNotifierProvider(
            create: (_) => LearnSpeakingChatViewModel(
              liveService: CasualLiveAudioService(apiKey: settings.apiKey, liveModel: settings.liveMedel),
              evaluationService: CasualEvaluationService(apiKey: settings.apiKey,model: settings.model),
            ),
            child: const LearnPeakingScreen(),
          )
        );
      },
    );
  }

