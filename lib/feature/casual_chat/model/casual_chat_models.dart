enum CasualChatStage {
  configuring,
  connecting,
  conversing,
  evaluating,
  completed,
  error,
}

enum FirstSpeaker {
  userFirst,
  aiFirst,
}

class ChatTurnTranscript {
  final bool isUser;
  final String text;
  final DateTime timestamp;

  ChatTurnTranscript({
    required this.isUser,
    required this.text,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class FluencyEvaluationResult {
  final int overallScore; // 0 - 100
  final double estimatedIeltsBand; // e.g., 6.5
  final int fluencyAndCoherenceScore;
  final int lexicalResourceScore;
  final int grammaticalRangeScore;
  final int pronunciationScore;
  final String pacingAndHesitationFeedback;
  final String overallFeedback;
  final List<String> strengths;
  final List<String> improvements;

  const FluencyEvaluationResult({
    required this.overallScore,
    required this.estimatedIeltsBand,
    required this.fluencyAndCoherenceScore,
    required this.lexicalResourceScore,
    required this.grammaticalRangeScore,
    required this.pronunciationScore,
    required this.pacingAndHesitationFeedback,
    required this.overallFeedback,
    required this.strengths,
    required this.improvements,
  });

  factory FluencyEvaluationResult.fromJson(Map<String, dynamic> json) {
    return FluencyEvaluationResult(
      overallScore: (json['overallScore'] as num?)?.toInt() ?? 0,
      estimatedIeltsBand:
          (json['estimatedIeltsBand'] as num?)?.toDouble() ?? 5.5,
      fluencyAndCoherenceScore:
          (json['fluencyAndCoherenceScore'] as num?)?.toInt() ?? 0,
      lexicalResourceScore:
          (json['lexicalResourceScore'] as num?)?.toInt() ?? 0,
      grammaticalRangeScore:
          (json['grammaticalRangeScore'] as num?)?.toInt() ?? 0,
      pronunciationScore:
          (json['pronunciationScore'] as num?)?.toInt() ?? 0,
      pacingAndHesitationFeedback:
          json['pacingAndHesitationFeedback'] as String? ?? '',
      overallFeedback: json['overallFeedback'] as String? ?? '',
      strengths: (json['strengths'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      improvements: (json['improvements'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}