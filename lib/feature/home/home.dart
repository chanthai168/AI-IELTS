import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/home/widget/modal_action_card.dart';

class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 241, 240, 241),
      appBar: AppBar(
        backgroundColor:const Color.fromARGB(255, 241, 240, 241),
        title: Text("AI IELTS",),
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
              title: 'Listening & Reading',
              color: const Color(0xFFB4E614),
              route: '/listening',
            ),
            ModeActionCard(
              title: 'Learn Speaking',
              color: const Color.fromARGB(255, 230, 20, 31),
              route: '/learn-speaking',
            ),

            ModeActionCard(
              title: 'Speaking Test',
              color: const Color(0xFF00E5FF),
              route: '/casual-chat',
            ),
          ],
        ),
      ),
    );
  }
}