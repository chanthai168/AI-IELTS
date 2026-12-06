import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:myfirstapp/app/router/animated_branch_container.dart';
import 'package:myfirstapp/app/router/listening_route.dart';
import 'package:myfirstapp/app/router/shadowing_route.dart';
import 'package:myfirstapp/app/router/transitions.dart';
import 'package:myfirstapp/feature/home/home.dart';
import 'package:myfirstapp/feature/listening/listening_screen.dart';
import 'package:myfirstapp/feature/shadowing/showdowing_screen.dart';
import 'package:myfirstapp/feature/shell/scaffold_with_navbar.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [

    // Navigation bar logic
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
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        
        // Tab 1: Setting
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/setting',
              name: 'setting',
              builder:(context, state) => const HomeScreen(),
            ),
          ],
        ),
        
       
      ],
    ),

    // Modal popup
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

    

  ],

  

);