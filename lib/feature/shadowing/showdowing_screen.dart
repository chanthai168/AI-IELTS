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

  static const Map<String, String> _lessonDomains = {
    'Presentation': 'Project presentation',
    'Software Engineering Interview':
        'Software engineering behavioral interview',
    'Everyday English': 'Everyday conversation',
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
    final domain = _lessonDomains[lesson.title];
    if (domain == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No shadowing setup for "${lesson.title}" yet')),
      );
      return;
    }
    final uri = Uri(
      path: "/shadowing/practice",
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
    this.minTurn = 1,
    this.maxTurn,
  });

  final int turn;
  final VoidCallback onIncreaseTurn;
  final VoidCallback onDecreaseTurn;
  final int minTurn;
  final int? maxTurn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final canDecrease = turn > minTurn;
    final canIncrease = maxTurn == null || turn < maxTurn!;

    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.45),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepperButton(
                icon: Icons.remove_rounded,
                tooltip: 'Decrease turns',
                enabled: canDecrease,
                onTap: canDecrease ? onDecreaseTurn : null,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 92),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$turn',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                          height: 1.1,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        turn == 1 ? 'TURN' : 'TURNS',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _StepperButton(
                icon: Icons.add_rounded,
                tooltip: 'Increase turns',
                enabled: canIncrease,
                onTap: canIncrease ? onIncreaseTurn : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled
            ? colorScheme.primary.withValues(alpha: 0.12)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: enabled
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

/// Material 3 card with subtle border, top meta row, and circular chevron affordance.
/// Kept private so `_ShadowingScreenState` owns its presentation.
class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.leadingIcon,
    this.accentColor,
    this.onTap,
  });

  final Lesson lesson;
  final IconData leadingIcon;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = accentColor ?? colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias, // ripples honour the rounded corners
        child: InkWell(
          onTap: onTap,
          splashColor: accent.withValues(alpha: 0.12),
          highlightColor: accent.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Leading icon badge with soft tinted background
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accent.withValues(alpha: 0.18),
                        accent.withValues(alpha: 0.08),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Icon(
                    leadingIcon,
                    color: accent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // Meta row (number + level) and title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            lesson.number.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _LevelChip(level: lesson.level),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lesson.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Circular chevron affordance
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level});

  final String level;

  Color _chipColor(BuildContext context) {
    final normalized = level.toLowerCase();
    if (normalized.contains('a1') || normalized.contains('a2') || normalized.contains('beginner')) {
      return const Color(0xFF10B981); // Emerald
    }
    if (normalized.contains('b1') || normalized.contains('b2') || normalized.contains('intermediate')) {
      return const Color.fromARGB(255, 1, 145, 21); // Amber
    }
    if (normalized.contains('c1') || normalized.contains('c2') || normalized.contains('advanced')) {
      return const Color(0xFFEF4444); // Coral Red
    }
    return Theme.of(context).colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _chipColor(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        level,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
              letterSpacing: 0.3,
            ),
      ),
    );
  }
}