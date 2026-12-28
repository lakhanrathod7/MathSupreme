import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/tables/presentation/screens/tables_list_screen.dart';
import '../../features/tables/presentation/screens/table_detail_screen.dart';
import '../../features/squares/presentation/screens/squares_list_screen.dart';
import '../../features/squares/presentation/screens/square_detail_screen.dart';
import '../../features/adventure/presentation/screens/adventure_screen.dart';
import '../../features/games/presentation/screens/games_screen.dart';
import '../../features/tricks/presentation/screens/tricks_list_screen.dart';
import '../../features/tricks/presentation/screens/trick_detail_screen.dart';
import '../../features/tricks/presentation/screens/trick_practice_screen.dart';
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
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/progress',
        builder: (context, state) => const ProgressScreen(),
      ),
      GoRoute(
        path: '/achievements',
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/adventure',
        builder: (context, state) => const AdventureScreen(),
      ),
      GoRoute(
        path: '/duel',
        builder: (context, state) => const DuelScreen(),
      ),
      GoRoute(
        path: '/custom-quiz',
        builder: (context, state) => const CustomQuizScreen(),
      ),
      GoRoute(
        path: '/survival',
        builder: (context, state) => const SurvivalScreen(),
      ),
      GoRoute(
        path: '/zen',
        builder: (context, state) => const ZenScreen(),
      ),
      GoRoute(
        path: '/tables',
        builder: (context, state) => const TablesListScreen(),
      ),
      GoRoute(
        path: '/tables/detail',
        builder: (context, state) {
          final number = state.extra as int;
          return TableDetailScreen(tableNumber: number);
        },
      ),
      GoRoute(
        path: '/squares',
        builder: (context, state) => const SquaresListScreen(),
      ),
      GoRoute(
        path: '/squares/detail',
        builder: (context, state) {
          final args = state.extra;
          return SquareDetailScreen(detailArgs: args);
        },
      ),
      GoRoute(
        path: '/games',
        builder: (context, state) => const GamesScreen(),
      ),
      GoRoute(
        path: '/tricks',
        builder: (context, state) => const TricksListScreen(),
      ),
      GoRoute(
        path: '/tricks/detail',
        builder: (context, state) {
          final trick = state.extra as MathTrick;
          return TrickDetailScreen(trick: trick);
        },
      ),
      GoRoute(
        path: '/tricks/practice',
        builder: (context, state) {
          final trick = state.extra as MathTrick;
          return TrickPracticeScreen(trick: trick);
        },
      ),
      GoRoute(
        path: '/gameplay',
        builder: (context, state) {
          final args = (state.extra as Map<String, dynamic>?) ?? {};
          return GameplayScreen(gameArgs: args);
        },
      ),
      GoRoute(
        path: '/gameplay/results',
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
