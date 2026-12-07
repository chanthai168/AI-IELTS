/// Which practice flow the user picked on the lesson screen.
enum PracticeMode { listening, reading }

class ListeningContent {
  final String title;
  final String domain;
  final String level;

  /// Reading mode: ~10 lines. Listening mode: a single 25-40 word passage
  /// stored as one entry.
  final List<String> lines;

  const ListeningContent({
    required this.title,
    required this.domain,
    required this.level,
    required this.lines,
  });

  String get fullText => lines.join('\n');

  int get wordCount => RegExp(r'\S+').allMatches(fullText).length;

  factory ListeningContent.fromJson(
    Map<String, dynamic> json, {
    required String domain,
    required String level,
  }) {
    // Listening mode returns {"title", "text"}; reading mode returns
    // {"title", "lines": [...]}.
    final text = (json['text'] as String?)?.trim() ?? '';

    return ListeningContent(
      title: (json['title'] as String?) ?? '$domain Listening',
      domain: domain,
      level: level,
      lines: text.isNotEmpty
          ? [text]
          : (json['lines'] as List<dynamic>? ?? [])
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList(),
    );
  }
}

class QuizQuestion {
  final String question;
  final List<String> options; // Exactly 4 options
  final int correctIndex; // 0..3

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  String get correctAnswer =>
      (correctIndex >= 0 && correctIndex < options.length)
          ? options[correctIndex]
          : '';

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return QuizQuestion(
      question: (json['question'] as String?) ?? '',
      options: rawOptions,
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Saved in session: {question, user's answer}
class UserQuizAnswer {
  final String question;
  final String userAnswer;
  final String correctAnswer;

  const UserQuizAnswer({
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
  });

  bool get isCorrect => userAnswer.trim() == correctAnswer.trim();

  Map<String, dynamic> toJson() => {
        'question': question,
        'userAnswer': userAnswer,
      };
}

class QuestionFeedback {
  final String question;
  final String userAnswer;
  final bool isCorrect;
  final String explanation;

  const QuestionFeedback({
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
    required this.explanation,
  });

  factory QuestionFeedback.fromJson(Map<String, dynamic> json) {
    return QuestionFeedback(
      question: (json['question'] as String?) ?? '',
      userAnswer: (json['userAnswer'] as String?) ?? '',
      isCorrect: (json['isCorrect'] as bool?) ?? false,
      explanation: (json['explanation'] as String?) ?? '',
    );
  }
}

class QuizEvaluation {
  final int score; // e.g., 0 to 100
  final int correctCount;
  final int totalQuestions;
  final String overallFeedback;
  final List<QuestionFeedback> details;

  const QuizEvaluation({
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.overallFeedback,
    required this.details,
  });

  factory QuizEvaluation.fromJson(Map<String, dynamic> json) {
    return QuizEvaluation(
      score: (json['score'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 4,
      overallFeedback: (json['overallFeedback'] as String?) ?? '',
      details: (json['details'] as List<dynamic>? ?? [])
          .map((e) => QuestionFeedback.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// One finished listening task: the hidden passage, its questions and what
/// the user picked. A list of these is what gets sent to the evaluator.
class ListeningTaskResult {
  final ListeningContent content;
  final List<QuizQuestion> questions;

  /// selectedIndices[i] = option index the user picked for questions[i].
  final List<int> selectedIndices;

  const ListeningTaskResult({
    required this.content,
    required this.questions,
    required this.selectedIndices,
  });

  String userAnswerAt(int i) => questions[i].options[selectedIndices[i]];

  bool isCorrectAt(int i) => selectedIndices[i] == questions[i].correctIndex;

  int get correctCount {
    var n = 0;
    for (var i = 0; i < questions.length; i++) {
      if (isCorrectAt(i)) n++;
    }
    return n;
  }
}
