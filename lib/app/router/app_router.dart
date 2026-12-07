import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/feature/onboarding/onboarding_screen.dart';
import 'package:myfirstapp/feature/setting/view/onboarding_screen.dart';
import 'package:provider/provider.dart';
import 'package:myfirstapp/app/router/animated_branch_container.dart';
import 'package:myfirstapp/app/router/listening_route.dart';
import 'package:myfirstapp/app/router/shadowing_route.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/feature/home/home.dart';
import 'package:myfirstapp/feature/listening_reading/listening_reading_screen.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:myfirstapp/feature/shadowing/showdowing_screen.dart';
import 'package:myfirstapp/feature/shell/scaffold_with_navbar.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AppSettings settings) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  refreshListenable: settings, // ← THE FIX
  redirect: (context, state) {
    final isOnboarding = state.matchedLocation == '/onboarding';
    if (!settings.onboarded && !isOnboarding) return '/onboarding';
    if (settings.onboarded && isOnboarding) return '/';
    return null;
  },
  routes: [
    // 1. Onboarding (full screen, outside the shell)
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // 2. Main app with bottom navigation
    StatefulShellRoute(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      navigatorContainerBuilder: (context, navigationShell, children) {
        return AnimatedBranchContainer(
          currentIndex: navigationShell.currentIndex,
          children: children,
        );
      },
      branches: [
        // Tab 0: Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              name: 'home',
              builder: (context, state) => const HomeScreen(), // ← clean now
            ),
          ],
        ),

        // Tab 1: Setting
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/setting',
              name: 'setting',
              builder: (context, state) => const SettingsScreen(), // temporary
            ),
          ],
        ),
      ],
    ),

    // ===== Keep all your other routes (shadowing, listening...) =====
    GoRoute(
      path: '/shadowing',
      name: 'shadowing',
      pageBuilder: (context, state) => slidePage(
        state: state,
        from: SlideFrom.bottom,
        child: const ShadowingScreen(),
        curve: Curves.linearToEaseOut,
        duration: const Duration(milliseconds: 300),
      ),
    ),

    shadowingRoute(
      path: '/seinterview',
      name: 'seinterview',
      defaultDomain: 'software engineering technical & behavioral interview',
    ),
    shadowingRoute(
      path: '/everyday-english',
      name: 'everyday-english',
      defaultDomain: 'everyday casual & social English conversation',
    ),
    shadowingRoute(
      path: '/presentation',
      name: 'presentation',
      defaultDomain: 'project presentation',
    ),

    GoRoute(
      path: '/listening',
      name: 'listening',
      pageBuilder: (context, state) => slidePage(
        state: state,
        from: SlideFrom.bottom,
        child: const ListeningScreen(),
        curve: Curves.linearToEaseOut,
        duration: const Duration(milliseconds: 300),
      ),
    ),
    listeningSessionRoute(),
    readingSessionRoute(),
  ],
);