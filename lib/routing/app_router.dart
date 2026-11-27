import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/progress_repository.dart';
import '../domain/models/quiz_config.dart';
import '../ui/core/widgets/adaptive_shell.dart';
import '../ui/features/friends/views/friends_view.dart';
import '../ui/features/home/views/home_view.dart';
import '../ui/features/learn/views/learn_table_view.dart';
import '../ui/features/profile/views/profile_view.dart';
import '../ui/features/quiz/views/mixed_challenge_hub_view.dart';
import '../ui/features/quiz/views/quiz_view.dart';
import '../ui/features/settings/views/settings_view.dart';

/// Builds the declarative GoRouter tree for mobile, web, and desktop.
GoRouter createAppRouter(ProgressRepository progressRepository) {
  return GoRouter(
    initialLocation: '/trilha',
    routes: <RouteBase>[
      GoRoute(
        path: '/medalhas',
        redirect: (BuildContext context, GoRouterState state) => '/perfil',
      ),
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
                path: '/amigos',
                builder: (BuildContext context, GoRouterState state) {
                  return FriendsView(progressRepository: progressRepository);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/perfil',
                builder: (BuildContext context, GoRouterState state) {
                  return ProfileView(progressRepository: progressRepository);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/configuracoes',
                builder: (BuildContext context, GoRouterState state) {
                  return SettingsView(progressRepository: progressRepository);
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
          final String? speedParam = state.uri.queryParameters['speed'];
          final QuizSpeed speed = speedParam != null
              ? QuizSpeed.fromName(speedParam)
              : progressRepository.progress.settings.defaultSpeed;
          final int count =
              progressRepository.progress.settings.questionsPerRound;
          final QuizConfig config = QuizConfig(
            tableNumber: tableNumber?.clamp(1, 10),
            questionCount: count,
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
