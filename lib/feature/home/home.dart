import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/home/widget/modal_action_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        title: const Text(
          'AI IELTS',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Choose a practice mode',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ModeActionCard(
                title: 'Shadowing',
                subtitle: 'Mimic native rhythm & pronunciation',
                icon: Icons.record_voice_over_rounded,
                color: const Color(0xFF10B981), // Emerald
                route: '/shadowing',
              ),
              ModeActionCard(
                title: 'Listening & Reading',
                subtitle: 'Comprehension drills & exam passages',
                icon: Icons.menu_book_rounded,
                color: const Color(0xFF84CC16), // Vibrant Lime
                route: '/listening',
              ),
              ModeActionCard(
                title: 'Learn Speaking',
                subtitle: 'Talk with AI to improve speaking skill',
                icon: Icons.school_rounded,
                color: const Color(0xFFEF4444), // Coral Red
                route: '/learn-speaking',
              ),
              ModeActionCard(
                title: 'IELTS Speaking Test',
                subtitle: 'Real-time mock exam with AI feedback',
                icon: Icons.mic_rounded,
                color: const Color(0xFF06B6D4), // Deep Cyan
                route: '/casual-chat',
              ),
            ],
          ),
        ),
      ),
    );
  }
}