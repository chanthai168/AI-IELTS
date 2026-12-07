import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/data/model/lesson.dart';
import 'package:myfirstapp/feature/listening_reading/model/reading_models.dart';

class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key});

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  /// How many listen -> quiz tasks to finish before the final AI evaluation.
  static const List<int> _taskOptions = [1, 5, 10];

  PracticeMode _mode = PracticeMode.listening;
  int _taskCount = 5;

  static const Map<String, IconData> _lessonIcons = {
    'Technology': Icons.memory_outlined,
    'Business': Icons.business_center_outlined,
    'Everyday English': Icons.chat_bubble_outline,
  };

  List<Lesson> _buildLessons() {
    return [
      Lesson(
        number: 'Lesson 1',
        title: 'Technology',
        level: 'Upper-Intermediate',
      ),
      Lesson(
        number: 'Lesson 2',
        title: 'Business',
        level: 'Upper-Intermediate',
      ),
      Lesson(
        number: 'Lesson 3',
        title: 'Everyday English',
        level: 'Upper-Intermediate',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final List<Lesson> lessons = _buildLessons();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Listening & Reading'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<PracticeMode>(
                  segments: const [
                    ButtonSegment(
                      value: PracticeMode.listening,
                      icon: Icon(Icons.headphones_outlined),
                      label: Text('Listening'),
                    ),
                    ButtonSegment(
                      value: PracticeMode.reading,
                      icon: Icon(Icons.menu_book_outlined),
                      label: Text('Reading'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              ),
            ),
            if (_mode == PracticeMode.listening)
              _TaskCountPicker(
                options: _taskOptions,
                value: _taskCount,
                onChanged: (v) => setState(() => _taskCount = v),
              ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                itemCount: lessons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  return _LessonCard(
                    lesson: lesson,
                    leadingIcon: _lessonIcons[lesson.title] ?? Icons.school_outlined,
                    onTap: () => _openLesson(context, lesson),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openLesson(BuildContext context, Lesson lesson) {
    final uri = switch (_mode) {
      // Reading: exactly the route/flow you had before.
      PracticeMode.reading => Uri(
          path: '/listening/session',
          queryParameters: {
            'domain': lesson.title,
            'level': lesson.level,
          },
        ),
      // Listening: new audio-only flow with the chosen number of tasks.
      PracticeMode.listening => Uri(
          path: '/listening/practice',
          queryParameters: {
            'domain': lesson.title,
            'level': lesson.level,
            'tasks': '$_taskCount',
          },
        ),
    };
    context.push(uri.toString());
  }
}

/// "How many tasks before the final evaluation?" selector.
class _TaskCountPicker extends StatelessWidget {
  const _TaskCountPicker({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<int> options;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tasks before final evaluation',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final n in options)
                ChoiceChip(
                  label: Text('$n tasks'),
                  selected: n == value,
                  onSelected: (_) => onChanged(n),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Each task is a short audio clip (hidden text) with a few questions.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Material 3 card with proper ripple + chevron affordance.
/// Kept private so `_ShadowingScreenState` owns its presentation.
class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.leadingIcon,
    this.onTap,
  });

  final Lesson lesson;
  final IconData leadingIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias, // ripples honour the rounded corners
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Leading icon chip
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  leadingIcon,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),

              // Title + level
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lesson.number,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lesson.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _LevelChip(level: lesson.level),
                  ],
                ),
              ),

              // Navigable affordance
              Icon(
                Icons.arrow_forward,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level});
  final String level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        level,
        style: theme.textTheme.labelSmall?.copyWith(
          color: colorScheme.onSecondaryContainer,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}