import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:myfirstapp/feature/listening_reading/model/reading_models.dart';
import 'package:myfirstapp/feature/listening_reading/service/content_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_audio_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_evaluation_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_quiz_service.dart';

enum ListeningTaskStage {
  /// Generating text + speech + quiz for the current task.
  preparing,

  /// Audio is available; text stays hidden.
  listening,

  /// Answering the questions for the current task.
  takingQuiz,

  /// All tasks done, waiting for the AI evaluation.
  evaluating,
  completed,
  error,
}

/// Everything needed to run one task, produced ahead of time.
class PreparedListeningTask {
  final ListeningContent content;
  final Uint8List audio;
  final List<QuizQuestion> questions;

  const PreparedListeningTask({
    required this.content,
    required this.audio,
    required this.questions,
  });
}

/// Listening practice: N tasks, each = hidden 25-40 word passage -> TTS audio
/// -> MCQs. After the last task, all tasks + answers go to the AI evaluator.
class ListeningTaskViewModel extends ChangeNotifier {
  final String domain;
  final String level;
  final int totalTasks;
  final int questionsPerTask;

  final ListeningContentService contentService;
  final ListeningQuizService quizService;
  final ListeningEvaluationService evaluationService;
  final ListeningAudioService audioService;

  ListeningTaskViewModel({
    required this.domain,
    required this.level,
    required this.totalTasks,
    required this.contentService,
    required this.quizService,
    required this.evaluationService,
    required this.audioService,
    this.questionsPerTask = 2,
  }) : assert(totalTasks > 0) {
    startSession();
  }

  // ------------------------------------------------------------------ state

  ListeningTaskStage _stage = ListeningTaskStage.preparing;
  ListeningTaskStage get stage => _stage;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// 0-based index of the task being played / answered.
  int _taskIndex = 0;
  int get taskIndex => _taskIndex;
  int get taskNumber => _taskIndex + 1;
  bool get isLastTask => _taskIndex + 1 >= totalTasks;

  PreparedListeningTask? _current;

  /// Questions of the current task. The passage itself is deliberately NOT
  /// exposed while a task is running, so the UI cannot leak it.
  List<QuizQuestion> get questions => _current?.questions ?? const [];

  final Map<int, int> _selected = {};
  Map<int, int> get selectedOptions => Map.unmodifiable(_selected);
  bool get allAnswered =>
      questions.isNotEmpty && _selected.length == questions.length;

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  int _playCount = 0;
  int get playCount => _playCount;

  String? _audioError;
  String? get audioError => _audioError;

  bool get canAnswer =>
      _stage == ListeningTaskStage.listening && !_isPlaying && _playCount > 0;

  final List<ListeningTaskResult> _completed = [];

  /// Revealed only on the results screen.
  List<ListeningTaskResult> get completedTasks => List.unmodifiable(_completed);

  QuizEvaluation? _evaluation;
  QuizEvaluation? get evaluation => _evaluation;

  // ------------------------------------------------------------ internals

  final List<String> _usedTitles = [];
  Future<PreparedListeningTask>? _pending; // prefetched next task
  VoidCallback? _retryAction;
  int _session = 0; // bumped on restart/dispose to drop stale async results
  bool _disposed = false;

  bool _stale(int session) => _disposed || session != _session;

  void _setStage(ListeningTaskStage stage) {
    _stage = stage;
    if (stage != ListeningTaskStage.error) _errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _fail(Object error, VoidCallback retry) {
    _errorMessage = error.toString().replaceFirst('Exception: ', '');
    _retryAction = retry;
    _stage = ListeningTaskStage.error;
    _notify();
  }

  // ---------------------------------------------------------------- actions

  /// (Re)starts the whole session from task 1.
  Future<void> startSession() async {
    _session++;
    await audioService.stop();

    _completed.clear();
    _usedTitles.clear();
    _evaluation = null;
    _pending = null;
    _current = null;
    _retryAction = null;

    await _loadTask(0);
  }

  /// Retries whichever step failed (task preparation or evaluation) without
  /// throwing away tasks the user already finished.
  void retry() => _retryAction?.call();

  /// content -> (TTS audio || quiz) in parallel. Quiz is generated while the
  /// user is still listening so "Answer Questions" is instant.
  Future<PreparedListeningTask> _prepare(int index) async {
    final content = await contentService.generateContent(
      domain: domain,
      level: level,
      mode: PracticeMode.listening,
      taskNumber: index + 1,
      totalTasks: totalTasks,
      previousTitles: List.of(_usedTitles),
    );

    final audioFuture = audioService.synthesize(content.fullText);
    final quizFuture = quizService.generateQuiz(
      content: content,
      mode: PracticeMode.listening,
      questionCount: questionsPerTask,
    );
    // Prevent an "unhandled error" if the other future fails first.
    audioFuture.ignore();
    quizFuture.ignore();

    final audio = await audioFuture;
    final questions = await quizFuture;

    return PreparedListeningTask(
      content: content,
      audio: audio,
      questions: questions,
    );
  }

  Future<void> _loadTask(int index) async {
    final session = _session;

    _taskIndex = index;
    _current = null;
    _selected.clear();
    _playCount = 0;
    _isPlaying = false;
    _audioError = null;
    _setStage(ListeningTaskStage.preparing);

    try {
      final future = _pending ?? _prepare(index);
      _pending = null;
      final prepared = await future;
      if (_stale(session)) return;

      _current = prepared;
      _usedTitles.add(prepared.content.title);
      _setStage(ListeningTaskStage.listening);

      await playAudio(); // autoplay the first time
    } catch (e) {
      if (_stale(session)) return;
      _fail(e, () => _loadTask(index));
    }
  }

  /// Plays (or replays) the cached audio for the current task.
  Future<void> playAudio() async {
    final task = _current;
    if (task == null || _isPlaying || _stage != ListeningTaskStage.listening) {
      return;
    }

    final session = _session;
    _isPlaying = true;
    _playCount++;
    _audioError = null;
    _notify();

    try {
      await audioService.play(task.audio);
    } catch (e) {
      if (!_stale(session)) _audioError = 'Audio playback failed: $e';
    } finally {
      if (!_stale(session)) {
        _isPlaying = false;
        _notify();
      }
    }
  }

  /// Listening done -> show the questions and start preparing the next task.
  Future<void> proceedToQuestions() async {
    if (!canAnswer) return;

    await audioService.stop();
    _isPlaying = false;
    _setStage(ListeningTaskStage.takingQuiz);
    _prefetchNext();
  }

  void _prefetchNext() {
    final next = _taskIndex + 1;
    if (next >= totalTasks || _pending != null) return;
    final future = _prepare(next);
    future.ignore(); // errors surface when we await it in _loadTask
    _pending = future;
  }

  void selectOption(int questionIndex, int optionIndex) {
    if (_stage != ListeningTaskStage.takingQuiz) return;
    _selected[questionIndex] = optionIndex;
    _notify();
  }

  /// Saves this task's answers. More tasks left -> next task; otherwise the
  /// whole session is sent to the AI evaluator.
  Future<void> submitTask() async {
    final task = _current;
    if (task == null || !allAnswered || _stage != ListeningTaskStage.takingQuiz) {
      return;
    }

    _completed.add(
      ListeningTaskResult(
        content: task.content,
        questions: task.questions,
        selectedIndices: [
          for (var i = 0; i < task.questions.length; i++) _selected[i]!,
        ],
      ),
    );

    if (isLastTask) {
      await _evaluate();
    } else {
      await _loadTask(_taskIndex + 1);
    }
  }

  Future<void> _evaluate() async {
    final session = _session;
    _setStage(ListeningTaskStage.evaluating);

    try {
      final result = await evaluationService.evaluateListeningSession(
        domain: domain,
        level: level,
        tasks: List.of(_completed),
      );
      if (_stale(session)) return;

      _evaluation = result;
      _setStage(ListeningTaskStage.completed);
    } catch (e) {
      if (_stale(session)) return;
      _fail(e, _evaluate);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _session++;
    audioService.dispose();
    super.dispose();
  }
}
