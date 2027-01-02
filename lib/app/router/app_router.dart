import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/app/router/casual_chart_route.dart';
import 'package:myfirstapp/app/router/learn_speaking_route.dart';
import 'package:myfirstapp/feature/onboarding/onboarding_screen.dart';
import 'package:myfirstapp/feature/onboarding/onboarding_setting_service.dart';
import 'package:myfirstapp/feature/setting/view/setting_screen.dart';
import 'package:myfirstapp/app/router/animated_branch_container.dart';
import 'package:myfirstapp/app/router/listening_route.dart';
import 'package:myfirstapp/app/router/new_phrase_route.dart';
import 'package:myfirstapp/app/router/shadowing_route.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/feature/home/home.dart';
import 'package:myfirstapp/feature/listening_reading/listening_reading_screen.dart';
import 'package:myfirstapp/feature/shadowing/showdowing_screen.dart';
import 'package:myfirstapp/feature/shell/scaffold_with_navbar.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(OnboardingSettings onboarding) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  refreshListenable: onboarding,
  redirect: (context, state) {
    final isOnboarding = state.matchedLocation == '/onboarding';
    if (!onboarding.onboarded && !isOnboarding) return '/onboarding';
    if (onboarding.onboarded && isOnboarding) return '/';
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
      // Bottom Navigation
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },

      // Decide which screen to render frame by frame, which to freeze
      navigatorContainerBuilder: (context, navigationShell, children) {
        return AnimatedBranchContainer(
          currentIndex: navigationShell.currentIndex,
          children: children,
        );
      },

      // Each screen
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

    /// listening and Reading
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

    shadowingRoute(),
    ...newPhraseRoutes(),
    listeningSessionRoute(),
    readingSessionRoute(),
    casualChatRoute(),
    learnSpeakingRoute(),
  ],
);
