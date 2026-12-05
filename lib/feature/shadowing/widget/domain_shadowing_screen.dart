import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:myfirstapp/common/text_model/batch_accuracy_service.dart';
import 'package:myfirstapp/feature/shadowing/service/shadowing_session_service.dart';
import 'package:myfirstapp/feature/shadowing/viewmodel/voice_view_model.dart';

class DomainShadowingScreen extends StatelessWidget {
  final String domain;
  final String level;
  const DomainShadowingScreen({super.key,required this.domain,required this.level});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VoiceViewModel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              domain,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            Text(
              level,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          if (vm.canEvaluateNow)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: FilledButton.tonalIcon(
                onPressed: () =>
                    context.read<VoiceViewModel>().evaluateStoredTurns(),
                icon: const Icon(Icons.analytics_outlined, size: 18),
                label: const Text('Score Batch'),
              ),
            ),
          IconButton(
            onPressed: vm.isBusy ? null : context.read<VoiceViewModel>().resetAll,
            tooltip: 'Reset Session',
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Segmented Turn Stepper
                    _TurnStepperHeader(
                      completed: vm.storedTurnCount,
                      total: vm.batchSize,
                      statusText: vm.message,
                      isBusy: vm.isBusy,
                    ),
                    const SizedBox(height: 18),

                    // 2. Teleprompter Speaker Card
                    _TeleprompterCard(
                      sentence: vm.currentTargetSentence,
                      turnIndex: vm.storedTurnCount + 1,
                      canFetch: vm.canFetchPrompt,
                      onNext: () =>
                          context.read<VoiceViewModel>().loadNextSentence(),
                      onStageSelected: (stage) => context
                          .read<VoiceViewModel>()
                          .loadNextSentence(stageHint: stage),
                    ),
                    const SizedBox(height: 16),

                    // 3. Latest Spoken Capture
                    if (vm.lastTranscript != null) ...[
                      _SpokenCaptureCard(
                        transcript: vm.lastTranscript!,
                        turnNumber: vm.storedTurnCount,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 4. Queued Turns Preview (before AI batch evaluation)
                    if (vm.storedTurns.isNotEmpty &&
                        vm.latestEvaluation == null) ...[
                      _QueuedTurnsStrip(turns: vm.storedTurns),
                      const SizedBox(height: 16),
                    ],

                    // 5. AI Batch Evaluation Scorecard
                    if (vm.latestEvaluation != null)
                      _EvaluationScorecard(evaluation: vm.latestEvaluation!),
                  ],
                ),
              ),
            ),

            // 6. Bottom Studio Mic Dock
            _RecordingStudioDock(
              isRecording: vm.isRecording,
              isBusy: vm.isBusy,
              canRecord: vm.canToggleRecord,
              hasTarget: vm.currentTargetSentence != null &&
                  vm.currentTargetSentence!.isNotEmpty,
              onToggleRecord: () =>
                  context.read<VoiceViewModel>().toggleRecording(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Visual 5-step progress indicator showing queued turns before AI scoring.
class _TurnStepperHeader extends StatelessWidget {
  const _TurnStepperHeader({
    required this.completed,
    required this.total,
    required this.statusText,
    required this.isBusy,
  });

  final int completed;
  final int total;
  final String statusText;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'BATCH PROGRESS',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                '$completed of $total stored',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(total, (index) {
              final isDone = index < completed;
              final isCurrent = index == completed;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 7,
                  margin: EdgeInsets.only(right: index == total - 1 ? 0 : 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: isDone
                        ? colors.primary
                        : isCurrent
                            ? colors.primary.withValues(alpha: 0.35)
                            : colors.surfaceContainerHighest,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (isBusy) ...[
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  statusText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Main prompt card styled like a speaker teleprompter with stage quick-picks.
class _TeleprompterCard extends StatelessWidget {
  const _TeleprompterCard({
    required this.sentence,
    required this.turnIndex,
    required this.canFetch,
    required this.onNext,
    required this.onStageSelected,
  });

  final String? sentence;
  final int turnIndex;
  final bool canFetch;
  final VoidCallback onNext;
  final void Function(String stageHint) onStageSelected;

  static const _stages = <(String label, String hint)>[
    ('Opening', 'opening hook and agenda'),
    ('Progress', 'project milestones and metrics'),
    ('Blocker', 'explaining a delay diplomatically'),
    ('Q&A', 'wrapping up and inviting questions'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasSentence = sentence != null && sentence!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primaryContainer.withValues(alpha: 0.55),
            colors.surfaceContainerLowest,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.record_voice_over_rounded,
                        size: 14, color: colors.primary),
                    const SizedBox(width: 6),
                    Text(
                      hasSentence ? 'LINE #$turnIndex' : 'READY TO START',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: canFetch ? onNext : null,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                label: Text(hasSentence ? 'Next Line' : 'Start Pitch'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: SelectableText(
              hasSentence
                  ? '“$sentence”'
                  : 'Tap "Start Pitch" or choose a presentation stage below to generate 1–2 sentences to repeat aloud.',
              key: ValueKey(sentence ?? 'empty'),
              style: hasSentence
                  ? theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.38,
                      color: colors.onSurface,
                    )
                  : theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
            ),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _stages.map((stage) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(Icons.bolt_rounded, size: 15),
                    label: Text(stage.$1),
                    visualDensity: VisualDensity.compact,
                    onPressed:
                        canFetch ? () => onStageSelected(stage.$2) : null,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Displays the most recently captured voice transcript.
class _SpokenCaptureCard extends StatelessWidget {
  const _SpokenCaptureCard({
    required this.transcript,
    required this.turnNumber,
  });

  final String transcript;
  final int turnNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  size: 16, color: colors.secondary),
              const SizedBox(width: 6),
              Text(
                'CAPTURED • TURN $turnNumber',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: colors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(
            transcript,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Compact list of turns waiting in the queue before batch AI comparison.
class _QueuedTurnsStrip extends StatelessWidget {
  const _QueuedTurnsStrip({required this.turns});

  final List<ShadowingTurn> turns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      leading: Icon(Icons.layers_outlined, color: colors.primary, size: 20),
      title: Text(
        'Queued Turns (${turns.length})',
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        'Stored locally • AI compares all at once',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      children: turns
          .map(
            (t) => Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Turn ${t.turnNumber}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                  Text('Target: ${t.targetSentence}',
                      style: theme.textTheme.bodySmall),
                  Text(
                    'You: ${t.userTranscript}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

/// Rich scorecard rendered after AI compares the stored batch of turns.
class _EvaluationScorecard extends StatelessWidget {
  const _EvaluationScorecard({required this.evaluation});

  final BatchEvaluationResult evaluation;

  Color _scoreColor(double score, ColorScheme colors) {
    if (score >= 85) return Colors.green.shade700;
    if (score >= 65) return Colors.orange.shade800;
    return colors.error;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badgeColor = _scoreColor(evaluation.overallScore, colors);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Batch Evaluation',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      evaluation.summary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${evaluation.overallScore.round()}%',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          ...evaluation.results.map((item) {
            final itemColor = _scoreColor(item.score.toDouble(), colors);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Turn ${item.turn}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${item.score}%',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: itemColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Target: ${item.target}',
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    'Spoken: ${item.spoken}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (item.feedback.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      item.feedback,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Dedicated bottom recording dock with an animated studio mic control.
class _RecordingStudioDock extends StatelessWidget {
  const _RecordingStudioDock({
    required this.isRecording,
    required this.isBusy,
    required this.canRecord,
    required this.hasTarget,
    required this.onToggleRecord,
  });

  final bool isRecording;
  final bool isBusy;
  final bool canRecord;
  final bool hasTarget;
  final VoidCallback onToggleRecord;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final helperLabel = isRecording
        ? 'Listening... tap to finish turn'
        : isBusy
            ? 'Processing...'
            : hasTarget
                ? 'Tap mic & repeat the line aloud'
                : 'Load a presentation line above first';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isRecording ? 'ON AIR' : 'VOICE CAPTURE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: isRecording ? colors.error : colors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  helperLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: canRecord ? onToggleRecord : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: isRecording ? 116 : 64,
              height: 64,
              decoration: BoxDecoration(
                color: !canRecord
                    ? colors.surfaceContainerHighest
                    : isRecording
                        ? colors.error
                        : colors.primary,
                borderRadius: BorderRadius.circular(32),
                boxShadow: canRecord
                    ? [
                        BoxShadow(
                          color: (isRecording ? colors.error : colors.primary)
                              .withValues(alpha: 0.35),
                          blurRadius: isRecording ? 18 : 10,
                          spreadRadius: isRecording ? 2 : 0,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 28,
                    color: !canRecord
                        ? colors.onSurfaceVariant
                        : isRecording
                            ? colors.onError
                            : colors.onPrimary,
                  ),
                  if (isRecording) ...[
                    const SizedBox(width: 6),
                    Text(
                      'Stop',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onError,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}