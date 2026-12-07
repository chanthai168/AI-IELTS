import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/feature/listening_reading/viewmodel/listening_task_view_model.dart';
import 'package:provider/provider.dart';

/// Audio-only listening practice. The passage text is never shown while a
/// task is running; it is revealed on the results page only.
class ListeningTaskScreen extends StatelessWidget {
  final String domain;
  final String level;

  const ListeningTaskScreen({
    super.key,
    required this.domain,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<ListeningTaskViewModel>();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(domain),
        actions: [
          IconButton(
            tooltip: 'Restart session',
            icon: const Icon(Icons.refresh),
            onPressed: vm.startSession,
          ),
        ],
      ),
      body: SafeArea(
        child: switch (vm.stage) {
          ListeningTaskStage.preparing => _LoadingView(
              message: 'Preparing task ${vm.taskNumber} of ${vm.totalTasks}...',
            ),
          ListeningTaskStage.listening => _ListenView(vm: vm),
          ListeningTaskStage.takingQuiz => _QuizView(vm: vm),
          ListeningTaskStage.evaluating => const _LoadingView(
              message: 'Evaluating your listening...',
            ),
          ListeningTaskStage.completed => _ResultView(vm: vm),
          ListeningTaskStage.error => _ErrorView(
              message: vm.errorMessage ?? 'Something went wrong.',
              onRetry: vm.retry,
            ),
        },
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
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final int taskNumber;
  final int totalTasks;
  const _ProgressHeader({required this.taskNumber, required this.totalTasks});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Task $taskNumber of $totalTasks',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (taskNumber - 1) / totalTasks,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _ListenView extends StatelessWidget {
  final ListeningTaskViewModel vm;
  const _ListenView({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final status = vm.isPlaying
        ? 'Listening...'
        : vm.playCount == 0
            ? 'Starting audio...'
            : 'Audio finished';

    return Column(
      children: [
        _ProgressHeader(taskNumber: vm.taskNumber, totalTasks: vm.totalTasks),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primaryContainer,
                    ),
                    child: Icon(
                      vm.isPlaying ? Icons.graphic_eq : Icons.headphones,
                      size: 64,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    status,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The text is hidden. Listen carefully, then answer the questions.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (vm.audioError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      vm.audioError!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: vm.isPlaying ? null : vm.playAudio,
                    icon: const Icon(Icons.replay),
                    label: Text(vm.playCount == 0 ? 'Play' : 'Replay'),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: vm.canAnswer ? vm.proceedToQuestions : null,
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('Answer Questions'),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuizView extends StatelessWidget {
  final ListeningTaskViewModel vm;
  const _QuizView({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        _ProgressHeader(taskNumber: vm.taskNumber, totalTasks: vm.totalTasks),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: vm.questions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, qIndex) {
              final q = vm.questions[qIndex];
              final selected = vm.selectedOptions[qIndex];

              return Card(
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
                        'Question ${qIndex + 1} of ${vm.questions.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        q.question,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(q.options.length, (optIndex) {
                        final isSelected = selected == optIndex;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => vm.selectOption(qIndex, optIndex),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primaryContainer
                                    : theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    size: 20,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(q.options[optIndex])),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: vm.allAnswered ? vm.submitTask : null,
              child: Text(
                !vm.allAnswered
                    ? 'Answer All ${vm.questions.length} Questions'
                    : vm.isLastTask
                        ? 'Finish & Evaluate'
                        : 'Next Task',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  final ListeningTaskViewModel vm;
  const _ResultView({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eval = vm.evaluation!;
    final tasks = vm.completedTasks;

    // eval.details is flattened in task order; walk it with a running index.
    var flat = 0;
    final taskCards = <Widget>[];
    for (var t = 0; t < tasks.length; t++) {
      final task = tasks[t];
      final rows = <Widget>[];

      for (var q = 0; q < task.questions.length; q++) {
        final feedback = flat < eval.details.length ? eval.details[flat] : null;
        flat++;
        final correct = task.isCorrectAt(q);

        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      correct ? Icons.check_circle : Icons.cancel,
                      color: correct ? Colors.green : theme.colorScheme.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.questions[q].question,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Your answer: ${task.userAnswerAt(q)}'),
                if (!correct) ...[
                  const SizedBox(height: 2),
                  Text('Correct answer: ${task.questions[q].correctAnswer}'),
                ],
                if (feedback != null && feedback.explanation.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    feedback.explanation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }

      taskCards.add(
        Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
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
                  'Task ${t + 1} • ${task.correctCount}/${task.questions.length} correct',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                // The transcript is revealed here, after the quiz.
                Text(
                  'Transcript',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  task.content.fullText,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const Divider(height: 24),
                ...rows,
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
                  '${eval.score}%',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${eval.correctCount} / ${eval.totalQuestions} Correct',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                if (eval.overallFeedback.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    eval.overallFeedback,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Task Breakdown',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...taskCards,
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: vm.startSession,
            icon: const Icon(Icons.refresh),
            label: const Text('Practice Again'),
          ),
        ),
      ],
    );
  }
}
