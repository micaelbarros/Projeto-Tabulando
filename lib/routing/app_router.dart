import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/progress_repository.dart';
import '../domain/models/quiz_config.dart';
import '../ui/core/widgets/adaptive_shell.dart';
import '../ui/features/achievements/views/achievements_view.dart';
import '../ui/features/home/views/home_view.dart';
import '../ui/features/learn/views/learn_table_view.dart';
import '../ui/features/quiz/views/mixed_challenge_hub_view.dart';
import '../ui/features/quiz/views/quiz_view.dart';

/// Builds the declarative GoRouter tree for mobile, web, and desktop.
GoRouter createAppRouter(ProgressRepository progressRepository) {
  return GoRouter(
    initialLocation: '/trilha',
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return AdaptiveAppShell(
            navigationShell: navigationShell,
            progressRepository: progressRepository,
          );
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/trilha',
                builder: (BuildContext context, GoRouterState state) {
                  return HomeView(progressRepository: progressRepository);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/desafio',
                builder: (BuildContext context, GoRouterState state) {
                  return MixedChallengeHubView(
                    progressRepository: progressRepository,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/medalhas',
                builder: (BuildContext context, GoRouterState state) {
                  return AchievementsView(
                    progressRepository: progressRepository,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/tabuada/:number',
        builder: (BuildContext context, GoRouterState state) {
          final int tableNumber =
              int.tryParse(state.pathParameters['number'] ?? '') ?? 1;
          return LearnTableView(
            tableNumber: tableNumber.clamp(1, 10),
            progressRepository: progressRepository,
          );
        },
      ),
      GoRoute(
        path: '/quiz',
        builder: (BuildContext context, GoRouterState state) {
          final int? tableNumber =
              int.tryParse(state.uri.queryParameters['table'] ?? '');
          final QuizSpeed speed =
              QuizSpeed.fromName(state.uri.queryParameters['speed']);
          final QuizConfig config = QuizConfig(
            tableNumber: tableNumber?.clamp(1, 10),
            speed: speed,
          );
          return QuizView(
            config: config,
            progressRepository: progressRepository,
          );
        },
      ),
    ],
  );
}
