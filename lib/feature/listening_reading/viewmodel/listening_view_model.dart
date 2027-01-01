import 'package:flutter/foundation.dart';
import 'package:myfirstapp/feature/listening_reading/model/reading_models.dart';
import 'package:myfirstapp/feature/listening_reading/service/content_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_evaluation_service.dart';
import 'package:myfirstapp/feature/listening_reading/service/listening_quiz_service.dart';

enum ListeningStage {
  loadingContent,
  readingPassage,
  generatingQuiz,
  takingQuiz,
  evaluating,
  completed,
  error,
}

class ListeningViewModel extends ChangeNotifier {
  final String domain;
  final String level;
  final ListeningContentService contentService;
  final ListeningQuizService quizService;
  final ListeningEvaluationService evaluationService;

  ListeningViewModel({
    required this.domain,
    required this.level,
    required this.contentService,
    required this.quizService,
    required this.evaluationService,
  }) {
    startSession();
  }

  ListeningStage _stage = ListeningStage.loadingContent;
  ListeningStage get stage => _stage;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  ListeningContent? _content;
  ListeningContent? get content => _content;

  List<QuizQuestion> _questions = [];
  List<QuizQuestion> get questions => _questions;

  /// Maps questionIndex -> selectedOptionIndex (0..3)
  final Map<int, int> _selectedOptions = {};
  Map<int, int> get selectedOptions => Map.unmodifiable(_selectedOptions);

  /// Session list of {question, user's answer}
  final List<UserQuizAnswer> _sessionAnswers = [];
  List<UserQuizAnswer> get sessionAnswers => List.unmodifiable(_sessionAnswers);

  QuizEvaluation? _evaluation;
  QuizEvaluation? get evaluation => _evaluation;

  bool _isDisposed = false;

  bool get allQuestionsAnswered =>
      _questions.isNotEmpty && _selectedOptions.length == _questions.length;

  /// Step 1: Feed domain -> AI generates ~10 lines of content
  Future<void> startSession() async {
    _stage = ListeningStage.loadingContent;
    _errorMessage = null;
    _content = null;
    _questions = [];
    _selectedOptions.clear();
    _sessionAnswers.clear();
    _evaluation = null;
    notifyListeners();

    try {
      await for (final content in contentService.streamReadingContent(
        domain: domain,
        level: level,
      )) {
        if (_isDisposed) return;
        _content = content;
        notifyListeners();
      }
      if (_isDisposed) return;
      _stage = ListeningStage.readingPassage;
      notifyListeners();
    } catch (e) {
      if (_isDisposed) return;
      _errorMessage = e.toString();
      _stage = ListeningStage.error;
      notifyListeners();
    }
  }

  /// Step 2: Feed content -> AI generates 4 MCQs
  Future<void> proceedToQuiz() async {
    final currentContent = _content;
    if (currentContent == null || _stage != ListeningStage.readingPassage) {
      return;
    }

    _stage = ListeningStage.generatingQuiz;
    _errorMessage = null;
    notifyListeners();

    try {
      _questions = await quizService.generateQuiz(content: currentContent);
      _selectedOptions.clear();
      _stage = ListeningStage.takingQuiz;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _stage = ListeningStage.error;
      notifyListeners();
    }
  }

  /// Record user selection for a question
  void selectOption(int questionIndex, int optionIndex) {
    _selectedOptions[questionIndex] = optionIndex;
    notifyListeners();
  }

  /// Step 3 & 4: Save {question, user's answer} into session -> AI evaluates
  Future<void> submitQuiz() async {
    final currentContent = _content;
    if (currentContent == null || !allQuestionsAnswered) return;

    // Save user answers into session list
    _sessionAnswers.clear();
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final pickedIdx = _selectedOptions[i]!;
      _sessionAnswers.add(
        UserQuizAnswer(
          question: q.question,
          userAnswer: q.options[pickedIdx],
          correctAnswer: q.correctAnswer,
        ),
      );
    }

    _stage = ListeningStage.evaluating;
    _errorMessage = null;
    notifyListeners();

    try {
      _evaluation = await evaluationService.evaluateSession(
        content: currentContent,
        sessionAnswers: _sessionAnswers,
      );
      _stage = ListeningStage.completed;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _stage = ListeningStage.error;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
