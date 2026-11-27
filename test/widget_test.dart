import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabulando/app.dart';
import 'package:tabulando/data/repositories/progress_repository.dart';
import 'package:tabulando/data/services/local_storage_service.dart';
import 'package:tabulando/data/services/sound_service.dart';
import 'package:tabulando/domain/models/app_settings.dart';
import 'package:tabulando/domain/models/duck_customization.dart';
import 'package:tabulando/domain/models/quiz_config.dart';
import 'package:tabulando/ui/features/quiz/view_models/quiz_view_model.dart';
import 'package:tabulando/ui/features/quiz/views/quiz_view.dart';

void main() {
  testWidgets('Home renders on mobile and navigates to Learn Table 2', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ProgressRepository repo =
        ProgressRepository(store: MemoryKeyValueStore());
    await repo.load();

    await tester.pumpWidget(TabulandoApp(progressRepository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Tabulando'), findsOneWidget);
    expect(find.text('Escolha sua Tabuada'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Tabuada do 2'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tabuada do 2'));
    await tester.pumpAndSettle();

    expect(find.text('Tabuada completa (1 ao 10)'), findsOneWidget);
    expect(find.text('2 × 1 = 2'), findsWidgets);

    await tester.tap(find.text('Flashcard'));
    await tester.pumpAndSettle();
    expect(find.text('Mostrar'), findsOneWidget);
  });

  testWidgets('Desktop layout renders Duolingo-style sidebar cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ProgressRepository repo =
        ProgressRepository(store: MemoryKeyValueStore());
    await repo.load();

    await tester.pumpWidget(TabulandoApp(progressRepository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Tabulando'), findsOneWidget);
    expect(find.text('Trilha'), findsOneWidget);
    expect(find.text('Modo Corrida'), findsOneWidget);
    expect(find.text('Amigos'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Configurações'), findsOneWidget);
  });

  testWidgets(
    'Profile, Friends (Em breve), and Settings tabs work cleanly on mobile',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProgressRepository repo =
          ProgressRepository(store: MemoryKeyValueStore());
      await repo.load();

      await tester.pumpWidget(TabulandoApp(progressRepository: repo));
      await tester.pumpAndSettle();

      // 1. Navigate to Perfil and customize the Duck mascot.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();

      expect(find.text('Meu Perfil & Patinho'), findsOneWidget);
      expect(find.text('Guarda-Roupa do Patinho'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -360));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('hat_crown')));
      await tester.pumpAndSettle();
      expect(repo.progress.duckStyle.hat, DuckHat.crown);

      await tester.tap(find.text('👕 Roupas'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('outfit_superhero')));
      await tester.pumpAndSettle();
      expect(repo.progress.duckStyle.outfit, DuckOutfit.superhero);

      await tester.tap(find.text('🕶️ Acessórios'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('acc_sunglasses')));
      await tester.pumpAndSettle();
      expect(repo.progress.duckStyle.accessory, DuckAccessory.sunglasses);

      // 2. Navigate to Amigos ("Em breve").
      await tester.tap(find.text('Amigos'));
      await tester.pumpAndSettle();
      expect(find.text('A área de Amigos está chegando!'), findsOneWidget);
      expect(find.text('🚀 EM BREVE NO TABULANDO'), findsOneWidget);

      // 3. Navigate to Configurações (Ajustes on mobile bottom bar).
      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Configurações'), findsOneWidget);

      // Enable Dark Mode and Accessibility options.
      await tester.tap(find.byKey(const ValueKey<String>('theme_dark')));
      await tester.pumpAndSettle();
      expect(repo.progress.settings.themePreference, AppThemePreference.dark);

      await tester.tap(find.byKey(const ValueKey<String>('text_scale_large')));
      await tester.pumpAndSettle();
      expect(repo.progress.settings.textScale, AppTextScale.large);

      await tester.drag(find.byType(ListView), const Offset(0, -320));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('switch_high_contrast')));
      await tester.pumpAndSettle();
      expect(repo.progress.settings.highContrast, isTrue);

      await tester.drag(find.byType(ListView), const Offset(0, -220));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('switch_reduce_motion')));
      await tester.pumpAndSettle();
      expect(repo.progress.settings.reduceMotion, isTrue);

      await tester.drag(find.byType(ListView), const Offset(0, -220));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('switch_calm_mode')));
      await tester.pumpAndSettle();
      expect(repo.progress.settings.calmModeNoTimer, isTrue);

      await tester.drag(find.byType(ListView), const Offset(0, -340));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Efeitos sonoros'));
      await tester.pumpAndSettle();
      expect(repo.progress.settings.soundEnabled, isFalse);

      await tester.drag(find.byType(ListView), const Offset(0, -480));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('round_count_5')));
      await tester.pumpAndSettle();
      expect(repo.progress.settings.questionsPerRound, 5);
    },
  );

  testWidgets(
    'Modo Corrida marks wrong option red without advancing, then auto-advances on right answer',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProgressRepository repo =
          ProgressRepository(store: MemoryKeyValueStore());
      await repo.load();

      final QuizViewModel vm = QuizViewModel(
        config: const QuizConfig(tableNumber: 2, questionCount: 2),
        progressRepository: repo,
        soundService: const SilentSoundService(),
        enableTimer: false,
        correctAdvanceDelay: const Duration(milliseconds: 50),
      );
      addTearDown(vm.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: QuizView(
            config: vm.config,
            progressRepository: repo,
            viewModelOverride: vm,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap a wrong option on Q1 -> stays on Q1 and marks option red.
      final int answer1 = vm.currentQuestion.correctAnswer;
      final int wrong1 =
          vm.currentQuestion.options.firstWhere((int opt) => opt != answer1);
      await tester.tap(find.byKey(ValueKey<String>('option_$wrong1')));
      await tester.pumpAndSettle();

      expect(vm.currentIndex, 0);
      expect(vm.wrongSelectedOptions, contains(wrong1));
      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);

      // Tap the correct option on Q1 -> scores and auto-advances to Q2!
      await tester.tap(find.byKey(ValueKey<String>('option_$answer1')));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();

      expect(vm.score, greaterThan(0));
      expect(vm.currentIndex, 1);

      // Tap the correct option on Q2 -> auto-finishes round cleanly!
      final int answer2 = vm.currentQuestion.correctAnswer;
      await tester.tap(find.byKey(ValueKey<String>('option_$answer2')));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();

      expect(vm.isFinished, isTrue);
      expect(find.text('Mandou super bem! 🎉'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Correr Novamente'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Correr Novamente'), findsOneWidget);
      expect(repo.progress.progressForTable(2).bestStars, greaterThanOrEqualTo(2));
    },
  );
}
