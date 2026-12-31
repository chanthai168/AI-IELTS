import 'dart:core';

class ShadowingTurn {
  final int turnNumber;
  final String targetSentence;
  final String userTranscript;
  final DateTime timestamp;

  ShadowingTurn({
    required this.turnNumber,
    required this.targetSentence,
    required this.userTranscript,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'turn': turnNumber,
        'target': targetSentence,
        'spoken': userTranscript,
        'timestamp': timestamp.toIso8601String(),
      };
}

class ShadowingSessionService {
  final int batchSize;
  final List<ShadowingTurn> _turns = [];
  String? _currentTargetSentence;

  ShadowingSessionService({this.batchSize = 5});

  List<ShadowingTurn> get turns => List.unmodifiable(_turns);
  int get count => _turns.length;
  String? get currentTargetSentence => _currentTargetSentence;

  /// True once at least [batchSize] turns have been collected.
  bool get isBatchReady => _turns.length >= batchSize;

  /// Save the AI speaker's sentence before the user repeats it.
  void setCurrentTarget(String sentence) {
    _currentTargetSentence = sentence.trim();
  }

  /// Store the completed turn without scoring it locally.
  ShadowingTurn addTurn(String userTranscript) {
    final target = _currentTargetSentence;
    if (target == null || target.isEmpty) {
      throw StateError(
        'No target sentence set. Call setCurrentTarget() first.',
      );
    }
    
    final turn = ShadowingTurn(
      turnNumber: _turns.length + 1,
      targetSentence: target,
      userTranscript: userTranscript.trim(),
      timestamp: DateTime.now(),
    );


    _turns.add(turn);
    return turn;
  }

  /// Converts stored turns into a clean payload for the AI evaluator.
  List toPayload() {
    return _turns.map((t) => t.toJson()).toList();
  }

  void clearTurns() {
    _turns.clear();
    _currentTargetSentence = null;
  }
}