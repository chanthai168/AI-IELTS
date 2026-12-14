import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/feature/casual_chat/service/casual_evaluation_service.dart';
import 'package:myfirstapp/feature/casual_chat/service/casual_live_audio_service.dart';
import 'package:myfirstapp/feature/casual_chat/view/casual_chat_screen.dart';
import 'package:myfirstapp/feature/casual_chat/viewmodel/casual_chat_view_model.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:provider/provider.dart';

GoRoute casualChatRoute() {
    return GoRoute(
      path: '/casual-chat',
      pageBuilder: (context, state) {
        final settings = context.read<AppSettings>();
        return slidePage(
          state: state,
          from: SlideFrom.bottom,
          curve: Curves.linearToEaseOut,
          duration: const Duration(milliseconds: 400),
          
          child:ChangeNotifierProvider(
            create: (_) => CasualChatViewModel(
              liveService: CasualLiveAudioService(apiKey: settings.apiKey, liveModel: settings.liveMedel),
              evaluationService: CasualEvaluationService(apiKey: settings.apiKey,model: settings.model),
            ),
            child: const CasualChatScreen(),
          )
        );
      },
    );
  }

