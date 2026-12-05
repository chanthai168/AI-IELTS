import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/home_screen/widget/modal_action_card.dart';

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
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
            title: 'Listening',
            color: const Color(0xFFB4E614),
            route: '/listening',
          ),
        ],
      ),
    );
  }
}