import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabulando/app.dart';
import 'package:tabulando/data/repositories/progress_repository.dart';
import 'package:tabulando/data/services/local_storage_service.dart';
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

    // Toggle flashcard mode hides answers cleanly.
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
    expect(find.text('Desafio Rápido'), findsOneWidget);
    expect(find.text('Medalhas'), findsOneWidget);
  });

  testWidgets('QuizView answers question, awards points, and completes round', (
    WidgetTester tester,
  ) async {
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
      enableTimer: false,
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

    // Answer Q1 correctly
    final int answer1 = vm.currentQuestion.correctAnswer;
    await tester.tap(find.byKey(ValueKey<String>('option_$answer1')));
    await tester.pumpAndSettle();

    expect(vm.score, greaterThan(0));
    expect(find.text('Próxima Pergunta'), findsOneWidget);

    await tester.tap(find.text('Próxima Pergunta'));
    await tester.pumpAndSettle();

    // Answer Q2 correctly and finish round
    final int answer2 = vm.currentQuestion.correctAnswer;
    await tester.tap(find.byKey(ValueKey<String>('option_$answer2')));
    await tester.pumpAndSettle();

    expect(find.text('Ver Resultado Final 🏆'), findsOneWidget);
    await tester.tap(find.text('Ver Resultado Final 🏆'));
    await tester.pumpAndSettle();

    expect(find.text('Perfeito! Você brilhou! 👑'), findsOneWidget);
    expect(repo.progress.progressForTable(2).bestStars, 3);
  });
}
