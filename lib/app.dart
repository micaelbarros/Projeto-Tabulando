import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/repositories/progress_repository.dart';
import 'domain/models/app_settings.dart';
import 'routing/app_router.dart';
import 'ui/core/theme/app_theme.dart';

/// Root widget for the Tabulando math learning app.
/// Reactively applies Light/Dark theme, High Contrast, Text Scale, and Reduced Motion.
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

  ThemeMode _resolveThemeMode(AppThemePreference preference) {
    return switch (preference) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.progressRepository,
      builder: (BuildContext context, _) {
        final AppSettings settings = widget.progressRepository.progress.settings;
        return MaterialApp.router(
          title: 'Tabulando — Matemática Divertida',
          debugShowCheckedModeBanner: false,
          themeMode: _resolveThemeMode(settings.themePreference),
          theme: TabulandoTheme.build(
            isDark: false,
            highContrast: settings.highContrast,
            reduceMotion: settings.reduceMotion,
          ),
          darkTheme: TabulandoTheme.build(
            isDark: true,
            highContrast: settings.highContrast,
            reduceMotion: settings.reduceMotion,
          ),
          builder: (BuildContext context, Widget? child) {
            final MediaQueryData media = MediaQuery.of(context);
            final double combinedScale =
                (media.textScaler.scale(1.0) * settings.textScale.scale)
                    .clamp(0.85, 1.55);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(combinedScale),
                disableAnimations:
                    media.disableAnimations || settings.reduceMotion,
                highContrast: media.highContrast || settings.highContrast,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          routerConfig: _router,
        );
      },
    );
  }
}
