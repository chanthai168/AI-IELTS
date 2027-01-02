import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_audio_player_service.dart';
import 'package:myfirstapp/feature/shadowing/service/batch_accuracy_service.dart';
import 'package:myfirstapp/feature/shadowing/service/gemini_speaker_service.dart';
import 'package:myfirstapp/feature/shadowing/service/recording_service.dart';
import 'package:myfirstapp/feature/shadowing/service/shadowing_session_service.dart';
import 'package:myfirstapp/feature/shadowing/service/transcription_service.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_service.dart';

enum VoiceStatus {
  idle,
  loadingPrompt,
  speaking,
  starting,
  recording,
  transcribing,
  evaluating,
}

class VoiceViewModel extends ChangeNotifier {
  VoiceViewModel({
    required this._speakerService,
    required this._sessionService,
    required this._accuracyService,
    required this._transcriber,
    required this._ttsService,
    required this._player,
    RecordingService? recorder,
  }) : _recorder = recorder ?? RecordingService();

  final GeminiSpeakerService _speakerService;
  final ShadowingSessionService _sessionService;
  final BatchAccuracyService _accuracyService;
  final RecordingService _recorder;
  final TranscriptionService _transcriber;
  final GeminiTtsService _ttsService;
  final TtsAudioPlayer _player;

  VoiceStatus _status = VoiceStatus.idle;
  String _message = 'Tap "Next Line" to get a practice sentence.';
  String? _currentTargetSentence;
  String? _lastTranscript;
  BatchEvaluationResult? _latestEvaluation;
  String? _errorMessage;
  Uint8List? _cachedAudioBytes;
  bool _isDisposed = false;

  // --- State Getters ---
  VoiceStatus get status => _status;
  String get message => _message;
  String? get currentTargetSentence => _currentTargetSentence;
  String? get lastTranscript => _lastTranscript;
  BatchEvaluationResult? get latestEvaluation => _latestEvaluation;
  String? get errorMessage => _errorMessage;

  int get storedTurnCount => _sessionService.count;
  int get batchSize => _sessionService.batchSize;
  bool get isBatchReady => _sessionService.isBatchReady;
  List<ShadowingTurn> get storedTurns => _sessionService.turns;

  bool get isRecording => _status == VoiceStatus.recording;
  bool get isBusy =>
      _status == VoiceStatus.loadingPrompt ||
      _status == VoiceStatus.speaking ||
      _status == VoiceStatus.starting ||
      _status == VoiceStatus.transcribing ||
      _status == VoiceStatus.evaluating;

  bool get canFetchPrompt => !isBusy && !isRecording;
  bool get canToggleRecord =>
      !isBusy &&
      (_currentTargetSentence != null && _currentTargetSentence!.isNotEmpty ||
          isRecording);
  bool get canEvaluateNow =>
      !isBusy && !isRecording && _sessionService.turns.isNotEmpty;
  bool get canReplayAudio =>
      _cachedAudioBytes != null && !isBusy && !isRecording;

  /// Step 1: Ask the AI speaker for the next 1–2 repeatable sentences
  /// and register it in [ShadowingSessionService] as the active target.
  Future<void> loadNextSentence({String? stageHint}) async {
    if (!canFetchPrompt) return;

    _errorMessage = null;
    _set(VoiceStatus.loadingPrompt, 'Preparing the next practice line...');

    try {
      final sentence = await _speakerService.getNextSentence(
        stageHint: stageHint,
      );
      final clean = sentence.trim();
      if (clean.isEmpty) {
        _set(VoiceStatus.idle, 'Received an empty line. Try again.');
        return;
      }

      _currentTargetSentence = clean;
      _cachedAudioBytes = null;

      await speakMessage(clean);
      _sessionService.setCurrentTarget(clean);
      if (_errorMessage != null) {
        _set(
          VoiceStatus.idle,
          'Audio playback failed: $_errorMessage. You can still read the line.',
        );
        return;
      }

      _set(
        VoiceStatus.idle,
        'Repeat aloud: Turn ${_sessionService.count + 1} of ${_sessionService.batchSize}',
      );
    } catch (e) {
      _errorMessage = e.toString();
      _set(VoiceStatus.idle, 'Failed to load sentence: $e');
    }
  }

  /// step 1.1: Text to speech
  Future<void> speakMessage(String message) async {
    if (_isDisposed) return;
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    final previousStatus = _status;
    final previousMessage = _message;
    _errorMessage = null;

    _set(VoiceStatus.speaking, 'Speaking the line...');

    try {
      final audioBytes = await _ttsService.synthesizeSpeech(
        text: trimmed,
        characterId: 'Sulafat',
        tone: 'warm, clear, and conversational',
      );
      _cachedAudioBytes = audioBytes;
      await _player.playBytes(audioBytes, extension: 'wav');
    } catch (error, stackTrace) {
      _errorMessage = error.toString();
      debugPrint('Voice playback failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _set(VoiceStatus.idle, 'Audio playback failed: $error');
    } finally {
      if (_errorMessage == null) {
        _set(previousStatus, previousMessage);
      }
    }
  }

  Future<void> replayAudio() async {
    if (!canReplayAudio) return;
    final audioBytes = _cachedAudioBytes;
    if (audioBytes == null) return;

    final previousStatus = _status;
    final previousMessage = _message;
    _errorMessage = null;
    _set(VoiceStatus.speaking, 'Replaying the line...');

    try {
      await _player.playBytes(audioBytes, extension: 'wav');
    } catch (error, stackTrace) {
      _errorMessage = error.toString();
      debugPrint('Voice playback failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _set(VoiceStatus.idle, 'Audio playback failed: $error');
    } finally {
      if (_errorMessage == null) {
        _set(previousStatus, previousMessage);
      }
    }
  }

  /// Step 2: Start or stop microphone recording.
  Future<void> toggleRecording() async {
    if (isBusy) return;

    if (isRecording) {
      await _stopAndStoreTurn();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    if (_currentTargetSentence == null || _currentTargetSentence!.isEmpty) {
      _set(VoiceStatus.idle, 'Load a presentation sentence first.');
      return;
    }

    _errorMessage = null;
    _set(VoiceStatus.starting, 'Preparing microphone...');

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        _set(VoiceStatus.idle, 'Microphone permission denied.');
        return;
      }

      await _recorder.start();
      _set(VoiceStatus.recording, 'Recording... tap again to stop.');
    } catch (e) {
      _errorMessage = e.toString();
      _set(VoiceStatus.idle, 'Could not start recording: $e');
    }
  }

  /// Step 3: Stop recording, transcribe audio, and store the turn
  /// without scoring yet. Once [batchSize] turns are stored, evaluate all of them.
  Future<void> _stopAndStoreTurn() async {
    _set(VoiceStatus.transcribing, 'Transcribing your speech...');

    try {
      final audioPath = await _recorder.stop();
      if (audioPath == null || audioPath.isEmpty) {
        _set(VoiceStatus.idle, 'No audio captured.');
        return;
      }

      final transcript = (await _transcriber.transcribe(audioPath)).trim();
      if (transcript.isEmpty) {
        _set(VoiceStatus.idle, 'No speech detected. Please try repeating.');
        return;
      }

      _lastTranscript = transcript;

      // Store turn only (no local score calculation)
      final savedTurn = _sessionService.addTurn(transcript);

      if (_sessionService.isBatchReady) {
        _set(
          VoiceStatus.idle,
          'Turn ${savedTurn.turnNumber}/${_sessionService.batchSize} saved. Comparing batch...',
        );
        await evaluateStoredTurns();
      } else {
        _set(
          VoiceStatus.idle,
          'Saved turn ${savedTurn.turnNumber}/${_sessionService.batchSize}. Tap "Next Line" to continue.',
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
      _set(VoiceStatus.idle, 'Transcription failed: $e');
    }
  }

  /// Step 4: Send all stored turns to [BatchAccuracyService] to compare
  /// target vs. spoken transcripts and calculate scores.
  Future<void> evaluateStoredTurns({bool clearAfterSuccess = false}) async {
    if (isBusy || isRecording) return;
    if (_sessionService.turns.isEmpty) {
      _set(VoiceStatus.idle, 'No turns stored to evaluate yet.');
      return;
    }

    _errorMessage = null;
    _set(
      VoiceStatus.evaluating,
      'Evaluating ${_sessionService.count} turns with AI...',
    );

    try {
      final evaluation = await _accuracyService.evaluateTurns(
        _sessionService.turns,
      );
      _latestEvaluation = evaluation;

      if (clearAfterSuccess) {
        _sessionService.clearTurns();
        _currentTargetSentence = null;
      }

      _set(
        VoiceStatus.idle,
        'Evaluation complete (${evaluation.overallScore.toStringAsFixed(1)}%) — ${evaluation.summary}',
      );
    } catch (e) {
      _errorMessage = e.toString();
      _set(VoiceStatus.idle, 'Batch evaluation failed: $e');
    }
  }

  /// Resets the entire speaking session, stored turns, and latest evaluation.
  void resetAll() {
    _speakerService.resetSession();
    _sessionService.clearTurns();
    _currentTargetSentence = null;
    _cachedAudioBytes = null;
    _lastTranscript = null;
    _latestEvaluation = null;
    _errorMessage = null;
    _set(VoiceStatus.idle, 'Session reset. Tap "Next Line" to practice again.');
  }

  void _set(VoiceStatus status, String message) {
    if (_isDisposed) return;
    _status = status;
    _message = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _recorder.dispose();
    _transcriber.dispose();
    _ttsService.dispose();
    unawaited(_player.dispose());
    super.dispose();
  }
}
