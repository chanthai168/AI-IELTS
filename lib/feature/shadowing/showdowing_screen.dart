import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/common/widget/lesson_card.dart';
import 'package:myfirstapp/common/widget/turn_slide_card.dart';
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

  void _handleTurnChanged(int value) {
    setState(() {
      _turn = value.clamp(_minimumTurnCount, _maximumTurnCount);
    });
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
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
              child: TurnsSliderCard(
                title: 'Number of turns before evaluation.',
                value: turn,
                min: _minimumTurnCount,
                max: _maximumTurnCount,
                valueLabelBuilder: (v) => '$v ${v == 1 ? "Turn" : "Turns"}',
                sliderLabelBuilder: (v) => '$v ${v == 1 ? "turn" : "turns"}',
                onChanged: _handleTurnChanged,
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                itemCount: lessons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  return LessonCard(
                    lesson: lesson,
                    leadingIcon:
                        _lessonIcons[lesson.title] ?? Icons.school_outlined,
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
      path: '/shadowing/practice',
      queryParameters: {
        'domain': domain,
        'level': lesson.level,
        'turn': turn.toString(),
      },
    );
    context.push(uri.toString());
  }
}