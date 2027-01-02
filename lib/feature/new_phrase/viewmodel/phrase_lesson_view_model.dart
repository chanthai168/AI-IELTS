import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_category.dart';
import 'package:myfirstapp/feature/new_phrase/model/phrase_lesson.dart';
import 'package:myfirstapp/feature/new_phrase/service/cartesia_tts_service.dart';
import 'package:myfirstapp/feature/new_phrase/service/phrase_content_service.dart';
import 'package:myfirstapp/feature/new_phrase/storage/phrase_learning_repository.dart';
import 'package:myfirstapp/feature/shadowing/service/tts_audio_player_service.dart';

enum PhraseLessonStatus { loading, ready, error }

class PhraseLessonViewModel extends ChangeNotifier {
  PhraseLessonViewModel({
    required this.category,
    required this.level,
    required this.domain,
    required this.contentService,
    required this.learningRepository,
    required this.ttsService,
    required this.player,
  }) {
    unawaited(loadNextLesson());
  }

  final PhraseCategory category;
  final String level;
  final String domain;
  final PhraseContentService contentService;
  final PhraseLearningRepository learningRepository;
  final CartesiaTtsService ttsService;
  final TtsAudioPlayer player;

  PhraseLessonStatus _status = PhraseLessonStatus.loading;
  PhraseLessonStatus get status => _status;
  PhraseLesson? _lesson;
  PhraseLesson? get lesson => _lesson;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  String? _feedbackMessage;
  String? get feedbackMessage => _feedbackMessage;
  int? _playingIndex;
  int? get playingIndex => _playingIndex;
  bool _isSaving = false;
  bool get isSaving => _isSaving;
  bool _isLearned = false;
  bool get isLearned => _isLearned;
  bool _isDisposed = false;

  bool get isBusy =>
      _status == PhraseLessonStatus.loading ||
      _playingIndex != null ||
      _isSaving;

  Future<void> loadNextLesson() async {
    if (_isDisposed) return;
    _status = PhraseLessonStatus.loading;
    _lesson = null;
    _errorMessage = null;
    _feedbackMessage = null;
    _playingIndex = null;
    _isLearned = false;
    notifyListeners();

    try {
      _lesson = await contentService.generateLesson(
        category: category,
        level: level,
        domain: domain,
      );
      if (_isDisposed) return;
      _status = PhraseLessonStatus.ready;
      notifyListeners();
    } catch (error) {
      if (_isDisposed) return;
      _errorMessage = error.toString();
      _status = PhraseLessonStatus.error;
      notifyListeners();
    }
  }

  Future<void> playTarget() => _playText(_lesson?.term ?? '', -1);

  Future<void> playMeaning() => _playText(_lesson?.meaning ?? '', -2);

  Future<void> playUsagePattern() => _playText(_lesson?.usagePattern ?? '', -3);

  Future<void> playUsageNote() => _playText(_lesson?.usageNote ?? '', -4);

  Future<void> playExample(int exampleIndex) async {
    final examples = _lesson?.examples;
    if (examples == null ||
        exampleIndex < 0 ||
        exampleIndex >= examples.length) {
      return;
    }
    await _playText(examples[exampleIndex].text, exampleIndex);
  }

  Future<void> markLearned() async {
    final currentLesson = _lesson;
    if (currentLesson == null || isBusy || _isLearned) return;
    final saved = await _save(currentLesson, PhraseLearningStatus.learned);
    if (!saved || _isDisposed) return;
    _isLearned = true;
    _feedbackMessage = 'Saved to your learned phrases.';
    notifyListeners();
  }

  Future<void> skipAsKnown() async {
    final currentLesson = _lesson;
    if (currentLesson == null || isBusy) return;
    final saved = await _save(currentLesson, PhraseLearningStatus.known);
    if (saved && !_isDisposed) await loadNextLesson();
  }

  Future<bool> _save(
    PhraseLesson currentLesson,
    PhraseLearningStatus learningStatus,
  ) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await learningRepository.record(
        lesson: currentLesson,
        status: learningStatus,
      );
      return true;
    } catch (error) {
      if (!_isDisposed) {
        _errorMessage = 'Could not save this item: $error';
      }
      return false;
    } finally {
      if (!_isDisposed) {
        _isSaving = false;
        notifyListeners();
      }
    }
  }

  Future<void> _playText(String text, int index) async {
    if (text.isEmpty || isBusy) return;
    _playingIndex = index;
    _errorMessage = null;
    notifyListeners();
    try {
      final audioBytes = await ttsService.synthesizeSpeech(text);
      if (_isDisposed) return;
      await player.playBytes(audioBytes, extension: 'wav');
    } catch (error) {
      if (!_isDisposed) {
        _errorMessage = 'Audio playback failed: $error';
      }
    } finally {
      if (!_isDisposed) {
        _playingIndex = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    ttsService.dispose();
    unawaited(player.dispose());
    super.dispose();
  }
}
