
import 'package:material_ui/material_ui.dart';

class AnimatedBranchContainer extends StatelessWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (final (index, child) in children.indexed)
          
          AnimatedSlide(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCirc,

            
            // branches left of current sit at -1, right of current at +1
            offset: Offset((index - currentIndex).toDouble(), 0),
            
            child: Offstage(
              // keep animating branches visible; hide those(1 page/screen away) fully off-screen
              offstage: (index - currentIndex).abs() > 1,

              // pause the frame of adjacent +-1 
              child: TickerMode(
                enabled: index == currentIndex,
                child: child,
              ),
            ),
          ),
      ],
    );
  }
}
