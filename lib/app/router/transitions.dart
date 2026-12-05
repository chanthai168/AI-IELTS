import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

enum SlideFrom { left, right, top, bottom }

CustomTransitionPage<T> slidePage<T>({
  required GoRouterState state,
  required Widget child,
  SlideFrom from = SlideFrom.right,
  Duration duration = const Duration(milliseconds: 300),
  Curve curve = Curves.easeOutCubic,
}) {
  final begin = switch (from) {
    SlideFrom.left => const Offset(-1, 0),
    SlideFrom.right => const Offset(1, 0),
    SlideFrom.top => const Offset(0, -1),
    SlideFrom.bottom => const Offset(0, 1),
  };

  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: curve)),
        child: child,
      );
    },
  );
}