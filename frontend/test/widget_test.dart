import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:skillora/app.dart';
import 'package:skillora/data/roles_data.dart';
import 'package:skillora/models/skillora_models.dart';
import 'package:skillora/utils/analyzer.dart';

void main() {
  test('All 8 role tracks provide 40 total interview prompts', () {
    expect(kRoleTracks.length, 8);
    final totalPrompts =
        kRoleTracks.fold<int>(0, (sum, role) => sum + role.prompts.length);
    expect(totalPrompts, 40);
  });

  test('Calibration and rubric evaluation compute bounded deterministic scores',
      () {
    final role = getRoleById(RoleId.frontendDeveloper);
    final calibrated = calibrateCompetenciesFromText(
      role: role,
      resumeText: role.sampleResumeText,
      jdText: role.sampleJobDescription,
      customSkills: const ['JavaScript', 'React', 'TypeScript'],
    );
    expect(calibrated.length, role.competencies.length);
    for (final score in calibrated.values) {
      expect(score, inInclusiveRange(25, 97));
    }

    final prompt = role.prompts.first;
    final evaluation = evaluateInterviewAnswer(
      roleId: role.id,
      prompt: prompt,
      rawAnswer:
          '1. First measure INP long task attribution in Chrome DevTools Performance profiler. '
          '2. Next wrap non-urgent table filter state updates inside startTransition and virtualize long lists. '
          '3. Finally use useMemo selectors to prevent unnecessary re-renders and layout reflow thrashing.',
    );
    expect(evaluation.score, greaterThanOrEqualTo(75));
    expect(evaluation.coveredConcepts.length, prompt.expectedConcepts.length);
  });

  testWidgets('Landing screen navigates into Discover, Audit, Roadmap, Interview',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SkilloraApp());
    await tester.pump();

    expect(find.text('Skillora'), findsWidgets);
    expect(
      find.text('Know exactly where you stand before you apply.'),
      findsOneWidget,
    );

    // Navigate from Landing -> Discover workspace
    await tester.tap(find.text('Get Started').first);
    await tester.pumpAndSettle();
    expect(find.text('REAL-TIME BENCHMARK'), findsOneWidget);

    // Navigate to Audit
    await tester.tap(find.text('Audit').first);
    await tester.pumpAndSettle();
    expect(find.text('Competency Audit'), findsOneWidget);

    // Navigate to Roadmap
    await tester.tap(find.text('Roadmap').first);
    await tester.pumpAndSettle();
    expect(find.text('Concrete Portfolio Deliverable'), findsOneWidget);

    // Navigate to Interview
    await tester.tap(find.text('Interview').first);
    await tester.pumpAndSettle();
    expect(find.text('15-Minute Mock Session'), findsOneWidget);
  });

  testWidgets('Mobile viewport renders without overflow errors',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SkilloraApp(initialRoute: AppRoute.discover));
    await tester.pumpAndSettle();
    expect(find.text('REAL-TIME BENCHMARK'), findsOneWidget);

    await tester.tap(find.text('Audit').last);
    await tester.pumpAndSettle();
    expect(find.text('Competency Audit'), findsOneWidget);
  });
}
