import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/scan/controller/exercise_detail_controller.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_info_chips.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_instructions_card.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_stats_row.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_target_muscles_card.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/log_sets_card.dart';

Widget _host(Widget child, {Brightness b = Brightness.light}) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp(
    theme: ThemeData(brightness: b),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  for (final b in Brightness.values) {
    testWidgets('detail sections render (${b.name})', (tester) async {
      final sets = <InlineWorkoutSetRow>[
        InlineWorkoutSetRow(setNumber: 1),
        InlineWorkoutSetRow(setNumber: 2, isCompleted: true),
      ].obs;
      var added = 0;
      await tester.pumpWidget(_host(
        Column(children: [
          const ExerciseInfoChips(category: 'home', difficulty: 'beginner', equipment: 'Bodyweight'),
          const ExerciseStatsRow(sets: '3-4', reps: '10-12', rest: '60s', duration: '15 min'),
          const ExerciseInstructionsCard(description: 'Desc text', steps: ['Step one', 'Step two']),
          const ExerciseTargetMusclesCard(muscles: ['Abs', 'Delts', 'Glutes'], primary: 'Abs'),
          LogSetsCard(sets: sets, onRepsChanged: (_, _) {}, onWeightChanged: (_, _) {}, onToggleDone: (_) {}, onAddSet: () => added++),
        ]),
        b: b,
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final t in ['Home', 'Beginner', 'Bodyweight', '3-4', '10-12', '60s', 'Sets', 'Rest', 'Description', 'Instructions', 'Step two', 'Target Muscles', 'Abs', 'Glutes', 'Log Your Sets', 'Set 2']) {
        expect(find.text(t), findsWidgets, reason: t);
      }
      await tester.ensureVisible(find.text('Add Set'));
      await tester.pump();
      await tester.tap(find.text('Add Set'));
      expect(added, 1);
    });
  }

  testWidgets('rest "60" gets an s suffix and empty stats hide', (tester) async {
    await tester.pumpWidget(_host(const Column(children: [ExerciseStatsRow(rest: '60'), ExerciseStatsRow()])));
    expect(find.text('60s'), findsOneWidget);
  });
}
