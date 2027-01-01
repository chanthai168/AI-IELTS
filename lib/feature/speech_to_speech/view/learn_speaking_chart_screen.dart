import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/common/widget/mode_chip.dart';
import 'package:myfirstapp/feature/speech_to_speech/model/casual_chat_models.dart';
import 'package:myfirstapp/feature/speech_to_speech/viewmodel/casual_chat_view_model.dart';
import 'package:myfirstapp/feature/speech_to_speech/viewmodel/learn_speaking_chat_view_model.dart';
import 'package:provider/provider.dart';

class LearnPeakingScreen extends StatelessWidget {
  const LearnPeakingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<LearnSpeakingChatViewModel>();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            vm.liveService.stopSession();
            context.pop();
          },
        ),
        title: Text(
          vm.stage == CasualChatStage.configuring
              ? 'Casual Voice Chat'
              : vm.selectedDomain,
        ),
        actions: [
          if (vm.stage != CasualChatStage.configuring)
            IconButton(
              tooltip: 'Change Settings',
              icon: const Icon(Icons.tune),
              onPressed: vm.resetToSetup,
            ),
        ],
      ),
      body: SafeArea(
        child: switch (vm.stage) {
          CasualChatStage.configuring => _SetupView(vm: vm),
          CasualChatStage.connecting => const _LoadingView(
            message: 'Connecting to Gemini Live...',
          ),
          CasualChatStage.conversing => _ConversingView(vm: vm),
          CasualChatStage.evaluating => const _LoadingView(
            message: 'Analyzing your voice fluency & grammar...',
          ),
          CasualChatStage.completed => _FluencyReportView(vm: vm),
          CasualChatStage.error => _ErrorView(
            message: vm.errorMessage ?? 'Something went wrong.',
            onRetry: vm.canRetryEvaluation
                ? vm.retryEvaluation
                : vm.startConversation,
            retryLabel: vm.canRetryEvaluation
                ? 'Retry Evaluation'
                : 'Try Again',
          ),
        },
      ),
    );
  }
}

class _SetupView extends StatelessWidget {
  final LearnSpeakingChatViewModel vm;
  const _SetupView({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Practice Real-Time Speaking',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Speak naturally for ${vm.targetTurns} turns. Your voice is recorded cleanly for AI fluency feedback.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),

              // 1. Who speaks first
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Who Speaks First?',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            ModeChip(
                              selected: vm.firstSpeaker == FirstSpeaker.aiFirst,
                              icon: Icons.smart_toy_rounded,
                              label: 'AI Speaks First',
                              onTap: () => vm.setFirstSpeaker(FirstSpeaker.aiFirst),
                            ),
                            ModeChip(
                              selected: vm.firstSpeaker == FirstSpeaker.userFirst,
                              icon: Icons.mic_rounded,
                              label: 'I Speak First',
                              onTap: () => vm.setFirstSpeaker(FirstSpeaker.userFirst),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Turn Count Slider
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Turns Before Evaluation',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${vm.targetTurns} Turns',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: vm.targetTurns.toDouble(),
                        min: 2,
                        max: 8,
                        divisions: 6,
                        label: '${vm.targetTurns} turns',
                        onChanged: (v) => vm.setTargetTurns(v.round()),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. IELTS Topic / Domain Selection
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IELTS Conversation Topic',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: CasualChatViewModel.availableDomains.map((d) {
                          final selected = vm.selectedDomain == d;
                          return ChoiceChip(
                            selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.0), // Change this value as needed
                            ),

                            label: Text(d),
                            selected: selected,
                            onSelected: (_) => vm.setDomain(d),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: vm.startConversation,
              icon: const Icon(Icons.mic),
              label: const Text('Start Voice Session'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConversingView extends StatelessWidget {
  final LearnSpeakingChatViewModel vm;
  const _ConversingView({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Turn Progress Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Turn ${vm.completedTurns} of ${vm.targetTurns}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        vm.isAiSpeaking
                            ? 'AI Partner Speaking...'
                            : (vm.isMuted
                                  ? 'Mic Muted'
                                  : 'Listening to You...'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: vm.completedTurns / vm.targetTurns,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Live Transcript Feed
        Expanded(
          child: vm.transcripts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        vm.isAiSpeaking ? Icons.graphic_eq : Icons.mic,
                        size: 56,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        vm.firstSpeaker == FirstSpeaker.aiFirst
                            ? 'AI is starting the conversation...'
                            : 'Go ahead and say hello to start!',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vm.transcripts.length,
                  itemBuilder: (context, index) {
                    final item = vm.transcripts[index];
                    return Align(
                      alignment: item.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        decoration: BoxDecoration(
                          color: item.isUser
                              ? theme.colorScheme.primaryContainer
                              : theme.colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.isUser ? 'You' : 'AI Partner',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: item.isUser
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.text,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: item.isUser
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Bottom Controls
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconButton.filledTonal(
                onPressed: vm.toggleMute,
                icon: Icon(vm.isMuted ? Icons.mic_off : Icons.mic),
                tooltip: vm.isMuted ? 'Unmute' : 'Mute',
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: vm.finishAndEvaluate,
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text('Evaluate Now'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FluencyReportView extends StatelessWidget {
  final LearnSpeakingChatViewModel vm;
  const _FluencyReportView({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eval = vm.evaluation!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Score & IELTS Band Banner
        Card(
          elevation: 0,
          color: theme.colorScheme.primaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'Band ${eval.estimatedIeltsBand.toStringAsFixed(1)}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Overall Fluency Score: ${eval.overallScore}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  eval.overallFeedback,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 4 IELTS Criteria Breakdown
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'IELTS Criteria Breakdown',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _ScoreRow(
                  label: 'Fluency & Coherence',
                  score: eval.fluencyAndCoherenceScore,
                ),
                _ScoreRow(
                  label: 'Pronunciation & Intonation',
                  score: eval.pronunciationScore,
                ),
                _ScoreRow(
                  label: 'Lexical Resource (Vocabulary)',
                  score: eval.lexicalResourceScore,
                ),
                _ScoreRow(
                  label: 'Grammatical Range & Accuracy',
                  score: eval.grammaticalRangeScore,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Audio Pacing & Hesitation Analysis
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Voice Delivery & Pacing',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  eval.pacingAndHesitationFeedback,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Strengths & Improvements
        if (eval.strengths.isNotEmpty) ...[
          Text(
            'Strengths',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...eval.strengths.map(
            (s) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: Text(s),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (eval.improvements.isNotEmpty) ...[
          Text(
            'Areas to Improve',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...eval.improvements.map(
            (tip) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.trending_up,
                color: theme.colorScheme.primary,
              ),
              title: Text(tip),
            ),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: vm.startConversation,
            icon: const Icon(Icons.refresh),
            label: const Text('Practice Another Session'),
          ),
        ),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final int score;
  const _ScoreRow({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              Text(
                '$score%',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: score / 100.0,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  final String message;
  const _LoadingView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final String retryLabel;
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.retryLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}
