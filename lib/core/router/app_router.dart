import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/shell/presentation/screens/main_shell_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/tables/presentation/screens/tables_list_screen.dart';
import '../../features/tables/presentation/screens/table_detail_screen.dart';
import '../../features/squares/presentation/screens/squares_list_screen.dart';
import '../../features/squares/presentation/screens/square_detail_screen.dart';
import '../../features/adventure/presentation/screens/adventure_screen.dart';
import '../../features/games/presentation/screens/games_screen.dart';
import '../../features/tricks/presentation/screens/tricks_list_screen.dart';
import '../../features/tricks/presentation/screens/trick_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/progress/presentation/screens/progress_screen.dart';
import '../../features/achievements/presentation/screens/achievements_screen.dart';
import '../../features/gameplay/presentation/screens/gameplay_screen.dart';
import '../../features/gameplay/presentation/screens/level_results_screen.dart';
import '../../features/duel/presentation/screens/duel_screen.dart';
import '../../features/custom_quiz/presentation/screens/custom_quiz_screen.dart';
import '../../features/survival/presentation/screens/survival_screen.dart';
import '../../features/zen/presentation/screens/zen_screen.dart';
import '../models/adventure_level.dart';
import '../models/math_trick.dart';
import '../models/quiz_result.dart';
import '../models/rank_system.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/achievements',
                builder: (context, state) => const AchievementsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Stack Sub-Routes
      GoRoute(
        path: '/adventure',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdventureScreen(),
      ),
      GoRoute(
        path: '/duel',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DuelScreen(),
      ),
      GoRoute(
        path: '/custom-quiz',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CustomQuizScreen(),
      ),
      GoRoute(
        path: '/survival',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SurvivalScreen(),
      ),
      GoRoute(
        path: '/zen',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ZenScreen(),
      ),
      GoRoute(
        path: '/tables',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TablesListScreen(),
      ),
      GoRoute(
        path: '/tables/detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final number = state.extra as int;
          return TableDetailScreen(tableNumber: number);
        },
      ),
      GoRoute(
        path: '/squares',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SquaresListScreen(),
      ),
      GoRoute(
        path: '/squares/detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra;
          return SquareDetailScreen(detailArgs: args);
        },
      ),
      GoRoute(
        path: '/games',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GamesScreen(),
      ),
      GoRoute(
        path: '/tricks',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TricksListScreen(),
      ),
      GoRoute(
        path: '/tricks/detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final trick = state.extra as MathTrick;
          return TrickDetailScreen(trick: trick);
        },
      ),
      GoRoute(
        path: '/gameplay',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final args = (state.extra as Map<String, dynamic>?) ?? {};
          return GameplayScreen(gameArgs: args);
        },
      ),
      GoRoute(
        path: '/gameplay/results',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return LevelResultsScreen(
            result: args['result'] as QuizResult,
            level: args['level'] as AdventureLevel?,
            mode: args['mode'] as String,
            topic: args['topic'] as String,
            stars: (args['stars'] as int?) ?? 0,
            wasPromoted: (args['wasPromoted'] as bool?) ?? false,
            newRank: args['newRank'] as RankInfo?,
          );
        },
      ),
    ],
  );
}
