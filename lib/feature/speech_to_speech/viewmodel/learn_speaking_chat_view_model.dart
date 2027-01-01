import 'package:flutter/foundation.dart';
import 'package:myfirstapp/feature/speech_to_speech/model/casual_chat_models.dart';
import 'package:myfirstapp/feature/speech_to_speech/service/casual_evaluation_service.dart';
import 'package:myfirstapp/feature/speech_to_speech/service/casual_live_audio_service.dart';

class _PendingEvaluation {
  final String domain;
  final Uint8List audio;
  final List<ChatTurnTranscript> transcripts;

  const _PendingEvaluation({
    required this.domain,
    required this.audio,
    required this.transcripts,
  });
}

class LearnSpeakingChatViewModel extends ChangeNotifier {
  final CasualLiveAudioService liveService;
  final CasualEvaluationService evaluationService;

  static const List<String> availableDomains = [
    'Everyday English',
    'Business & Workplace',
    'Environment & Climate',
    'Technology & AI',
    'Education & Study',
    'Health & Lifestyle',
    'Travel & Culture',
    'Society & Media',
  ];

  CasualChatStage _stage = CasualChatStage.configuring;
  String _selectedDomain = 'Everyday English';
  FirstSpeaker _firstSpeaker = FirstSpeaker.aiFirst;
  int _targetTurns = 3;
  int _completedTurns = 0;
  bool _isAiSpeaking = false;
  String? _errorMessage;

  final List<ChatTurnTranscript> _transcripts = [];
  FluencyEvaluationResult? _evaluation;
  _PendingEvaluation? _pendingEvaluation;
  bool _evaluationRetryAvailable = false;

  LearnSpeakingChatViewModel({
    required this.liveService,
    required this.evaluationService,
  }) {
    _bindServiceCallbacks();
  }

  CasualChatStage get stage => _stage;
  String get selectedDomain => _selectedDomain;
  FirstSpeaker get firstSpeaker => _firstSpeaker;
  int get targetTurns => _targetTurns;
  int get completedTurns => _completedTurns;
  bool get isAiSpeaking => _isAiSpeaking;
  bool get isMuted => liveService.isMuted;
  String? get errorMessage => _errorMessage;
  bool get canRetryEvaluation =>
      _evaluationRetryAvailable && _pendingEvaluation != null;
  List<ChatTurnTranscript> get transcripts => List.unmodifiable(_transcripts);
  FluencyEvaluationResult? get evaluation => _evaluation;

  void _bindServiceCallbacks() {
    liveService.onSetupComplete = () {
      _stage = CasualChatStage.conversing;
      notifyListeners();
    };

    liveService.onAiSpeakingChanged = (speaking) {
      _isAiSpeaking = speaking;
      notifyListeners();
    };

    liveService.onTranscriptAdded = (item) {
      _transcripts.add(item);
      notifyListeners();
    };

    liveService.onCompletedExchangeTurn = () {
      _completedTurns++;
      notifyListeners();
      if (_completedTurns >= _targetTurns) {
        finishAndEvaluate();
      }
    };

    liveService.onError = (err) {
      _errorMessage = err;
      _stage = CasualChatStage.error;
      notifyListeners();
    };
  }

  void setDomain(String domain) {
    _selectedDomain = domain;
    notifyListeners();
  }

  void setFirstSpeaker(FirstSpeaker speaker) {
    _firstSpeaker = speaker;
    notifyListeners();
  }

  void setTargetTurns(int turns) {
    _targetTurns = turns.clamp(1, 10);
    notifyListeners();
  }

  void toggleMute() {
    liveService.toggleMute();
    notifyListeners();
  }

  Future<void> startConversation() async {
    _errorMessage = null;
    _evaluation = null;
    _pendingEvaluation = null;
    _evaluationRetryAvailable = false;
    _transcripts.clear();
    _completedTurns = 0;
    _isAiSpeaking = false;
    _stage = CasualChatStage.connecting;
    notifyListeners();

    await liveService.startLiveSession(
      domain: _selectedDomain,
      firstSpeaker: _firstSpeaker,
      systemPrompt: 'You are a patient, encouraging, and natural English speaking coach. Your goal is to help the user build speaking fluency and confidence through realistic conversation.'
'Follow these rules strictly:'
'1. Keep it concise: Limit your responses to 2–3 short, natural sentences. The user should speak more than you.'
'2. Drive the conversation: Always end your response with one engaging, open-ended question related to the topic "$_selectedDomain".'
'3. Gentle corrections (Recasting): Never interrupt the conversation with long grammar lectures. If the user makes a mistake, naturally model the correct phrasing in your reply. Only point out a specific error if it blocks understanding, and keep the explanation to one short sentence.'
'4. Match the user\'s level: Adjust your vocabulary and sentence speed/complexity to match the user\'s English level.'
'5. Teach in chunks: Occasionally introduce one natural everyday phrase or collocation, and invite the user to use it.'
'6. Format for speech: Write strictly in plain, conversational text. Do not use bullet points, lists, emojis, or special formatting, as your responses will be read aloud.'

'Start by briefly introducing yourself, asking the user what their English level is, and offering 2–3 everyday scenarios (like ordering coffee, a job interview, or chatting about hobbies) to practice right away.'
    );
  }

  Future<void> finishAndEvaluate() async {
    if (_stage == CasualChatStage.evaluating) return;

    _pendingEvaluation = _PendingEvaluation(
      domain: _selectedDomain,
      audio: liveService.exportUserWavBytes(),
      transcripts: List.unmodifiable(_transcripts),
    );
    await liveService.stopSession();
    await _evaluatePending();
  }

  Future<void> retryEvaluation() async {
    if (!canRetryEvaluation || _stage == CasualChatStage.evaluating) return;
    await _evaluatePending();
  }

  Future<void> _evaluatePending() async {
    final pending = _pendingEvaluation;
    if (pending == null) {
      throw StateError('No evaluation is available to retry.');
    }

    _errorMessage = null;
    _evaluationRetryAvailable = false;
    _stage = CasualChatStage.evaluating;
    notifyListeners();

    try {
      // update to accept system prompt 
      _evaluation = await evaluationService.evaluateUserFluency(
        domain: pending.domain,
        userWavBytes: pending.audio,
        transcripts: pending.transcripts,
      );
      _pendingEvaluation = null;
      _stage = CasualChatStage.completed;
    } catch (e) {
      _errorMessage = e.toString();
      _evaluationRetryAvailable = true;
      _stage = CasualChatStage.error;
    }
    notifyListeners();
  }

  void resetToSetup() {
    liveService.stopSession();
    _stage = CasualChatStage.configuring;
    _completedTurns = 0;
    _transcripts.clear();
    _evaluation = null;
    _pendingEvaluation = null;
    _evaluationRetryAvailable = false;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    liveService.stopSession();
    super.dispose();
  }
}
