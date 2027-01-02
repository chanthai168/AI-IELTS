import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/new_phrase/viewmodel/phrase_lesson_view_model.dart';
import 'package:provider/provider.dart';

class PhraseLessonScreen extends StatelessWidget {
  const PhraseLessonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PhraseLessonViewModel>();
    final lesson = viewModel.lesson;

    return Scaffold(
      appBar: AppBar(
        title: Text('${viewModel.category.label} • ${viewModel.level}'),
      ),
      body: SafeArea(
        child: switch (viewModel.status) {
          PhraseLessonStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          PhraseLessonStatus.error => _GenerationError(
            message: viewModel.errorMessage ?? 'Could not load a lesson.',
            onRetry: viewModel.loadNextLesson,
          ),
          PhraseLessonStatus.ready when lesson != null => _LessonBody(
            viewModel: viewModel,
          ),
          PhraseLessonStatus.ready => const Center(
            child: Text('No lesson content was returned.'),
          ),
        },
      ),
    );
  }
}

class _GenerationError extends StatelessWidget {
  const _GenerationError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonBody extends StatelessWidget {
  const _LessonBody({required this.viewModel});

  final PhraseLessonViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final lesson = viewModel.lesson!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              if (viewModel.errorMessage != null)
                _FeedbackBanner(
                  message: viewModel.errorMessage!,
                  isError: true,
                ),
              if (viewModel.feedbackMessage != null)
                _FeedbackBanner(message: viewModel.feedbackMessage!),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.term,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _PlayableText(
                      text: lesson.meaning,
                      playing: viewModel.playingIndex == -2,
                      enabled: !viewModel.isBusy,
                      onPressed: viewModel.playMeaning,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    _PlayableText(
                      text: 'Usage pattern: ${lesson.usagePattern}',
                      playing: viewModel.playingIndex == -3,
                      enabled: !viewModel.isBusy,
                      onPressed: viewModel.playUsagePattern,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _PlayableText(
                      text: lesson.usageNote,
                      playing: viewModel.playingIndex == -4,
                      enabled: !viewModel.isBusy,
                      onPressed: viewModel.playUsageNote,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    _PlayButton(
                      label: 'Listen to the word or phrase',
                      playing: viewModel.playingIndex == -1,
                      enabled: !viewModel.isBusy,
                      onPressed: viewModel.playTarget,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Three examples',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (var index = 0; index < lesson.examples.length; index++)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: colors.secondaryContainer,
                            foregroundColor: colors.onSecondaryContainer,
                            child: Text('${index + 1}'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson.examples[index].text,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Pattern: ${lesson.examples[index].pattern}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Play example ${index + 1}',
                          onPressed: viewModel.isBusy
                              ? null
                              : () => viewModel.playExample(index),
                          icon: Icon(
                            viewModel.playingIndex == index
                                ? Icons.volume_up_rounded
                                : Icons.play_circle_outline_rounded,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: viewModel.isLearned
              ? SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: viewModel.isBusy
                        ? null
                        : viewModel.loadNextLesson,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next phrase'),
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: viewModel.isBusy
                            ? null
                            : viewModel.skipAsKnown,
                        child: const Text('I already know this'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: viewModel.isBusy
                            ? null
                            : viewModel.markLearned,
                        child: const Text('Mark learned'),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.label,
    required this.playing,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool playing;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: enabled ? onPressed : null,
      icon: Icon(
        playing ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
      ),
      label: Text(playing ? 'Playing…' : label),
    );
  }
}

class _PlayableText extends StatelessWidget {
  const _PlayableText({
    required this.text,
    required this.playing,
    required this.enabled,
    required this.onPressed,
    this.style,
  });

  final String text;
  final bool playing;
  final bool enabled;
  final VoidCallback onPressed;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: Text(text, style: style)),
      IconButton(
        tooltip: playing ? 'Playing' : 'Listen',
        visualDensity: VisualDensity.compact,
        onPressed: enabled ? onPressed : null,
        icon: Icon(
          playing ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
        ),
      ),
    ],
  );
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError
            ? colors.errorContainer
            : colors.secondaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }
}
