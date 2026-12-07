import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/data/model/lesson.dart';

class ShadowingScreen extends StatefulWidget {
  const ShadowingScreen({super.key});

  @override
  State<ShadowingScreen> createState() => _ShadowingScreenState();
}

class _ShadowingScreenState extends State<ShadowingScreen> {
  static const int _initialTurnCount = 3;
  static const int _minimumTurnCount = 1;
  static const int _maximumTurnCount = 7;

  static const Map<String, String> _lessonRoutes = {
    'Presentation': '/presentation',
    'Software Engineering Interview': '/seinterview',
    'Everyday English': '/everyday-english',
  };

  static const Map<String, String> _lessonDomains = {
    'Presentation': 'project presentation',
    'Software Engineering Interview':
        'software engineering technical and behavioral interview',
    'Everyday English': 'everyday casual and social English conversation',
  };

  static const Map<String, IconData> _lessonIcons = {
    'Technology': Icons.memory_outlined,
    'Casual Chat': Icons.chat_bubble_outline,
    'Listening': Icons.headphones_outlined,
  };

  int _turn = _initialTurnCount;

  void _handleIncreaseTurn() {
    setState(() {
      if (_turn < _maximumTurnCount) {
        _turn = _turn + 1;
      } else {
        _showTurnBoundaryMessage('Maximum turn limit is $_maximumTurnCount turns.');
      }
    });
  }

  void _handleDecreaseTurn() {
    setState(() {
      if (_turn > _minimumTurnCount) {
        _turn = _turn - 1;
      } else {
        _showTurnBoundaryMessage('Minimum turn limit is $_minimumTurnCount turn.');
      }
    });
  }

  void _showTurnBoundaryMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  List<Lesson> _buildLessons() {
    return [
      Lesson(
        number: 'Lesson 1',
        title: 'Presentation',
        level: 'Upper-Intermediate',
      ),
      Lesson(
        number: 'Lesson 2',
        title: 'Software Engineering Interview',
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
    final int turn = _turn;
    final List<Lesson> lessons = _buildLessons();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Shadowing'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _TurnSelectorBar(
              turn: turn,
              onIncreaseTurn: _handleIncreaseTurn,
              onDecreaseTurn: _handleDecreaseTurn,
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
                    onTap: () => _openLesson(context, lesson, turn),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openLesson(BuildContext context, Lesson lesson, int turn) {
    final route = _lessonRoutes[lesson.title];
    final domain = _lessonDomains[lesson.title];
    if (route == null || domain == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No shadowing setup for "${lesson.title}" yet')),
      );
      return;
    }
    final uri = Uri(
      path: route,
      queryParameters: {
        'domain': domain,
        'level': lesson.level,
        'turn': turn.toString(),
      },
    );
    context.push(uri.toString());
  }
}

class _TurnSelectorBar extends StatelessWidget {
  const _TurnSelectorBar({
    required this.turn,
    required this.onIncreaseTurn,
    required this.onDecreaseTurn,
  });

  final int turn;
  final VoidCallback onIncreaseTurn;
  final VoidCallback onDecreaseTurn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'Increase turns',
            onPressed: onIncreaseTurn,
            icon: const Icon(Icons.arrow_upward),
          ),
          IconButton(
            tooltip: 'Decrease turns',
            onPressed: onDecreaseTurn,
            icon: const Icon(Icons.arrow_downward),
          ),
          const SizedBox(width: 8),
          Text(
            '${turn.toString()} turns',
            style: const TextStyle(fontSize: 18),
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