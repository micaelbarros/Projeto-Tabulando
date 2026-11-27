import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/repositories/progress_repository.dart';
import 'routing/app_router.dart';
import 'ui/core/theme/app_theme.dart';

/// Root widget for the Tabulando math learning app.
class TabulandoApp extends StatefulWidget {
  const TabulandoApp({
    super.key,
    required this.progressRepository,
  });

  final ProgressRepository progressRepository;

  @override
  State<TabulandoApp> createState() => _TabulandoAppState();
}

class _TabulandoAppState extends State<TabulandoApp> {
  late final GoRouter _router = createAppRouter(widget.progressRepository);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tabulando — Matemática Divertida',
      debugShowCheckedModeBanner: false,
      theme: TabulandoTheme.build(),
      routerConfig: _router,
    );
  }
}
