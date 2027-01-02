import 'package:myfirstapp/feature/speech_to_speech/viewmodel/base_speaking_chat_view_model.dart.dart';

class CasualChatViewModel extends BaseSpeakingChatViewModel {
  CasualChatViewModel({
    required super.liveService,
    required super.evaluationService,
  });

  // Static members are not inherited, so this keeps
  // CasualChatViewModel.availableDomains working.
  static const availableDomains = BaseSpeakingChatViewModel.availableDomains;

  @override
  String get systemPrompt => '''
          'You are a friendly, natural English conversation partner helping the user practice spoken fluency on the IELTS-related topic: "$selectedDomain". '
          'Keep your responses conversational, engaging, and concise (2-3 sentences max per turn) so the user gets maximum speaking time. '
          'Ask open-ended follow-up questions naturally.''';
}