import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/home/widget/modal_action_card.dart';

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("AI Ielts",),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          spacing: 12,
          children: [
            ModeActionCard(
              title: 'Shadowing',
              color: const Color(0xFF00E600),
              route: '/shadowing',
            ),
            ModeActionCard(
              title: 'Casual chat',
              color: const Color(0xFF00E5FF),
              route: '/casual-chat',
            ),
            ModeActionCard(
              title: 'Listening & Reading',
              color: const Color(0xFFB4E614),
              route: '/listening',
            ),
          ],
        ),
      ),
    );
  }
}