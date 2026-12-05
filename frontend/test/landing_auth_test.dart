import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:skillora/app.dart';
import 'package:skillora/models/skillora_models.dart';

void main() {
  testWidgets('First screen displays clickable Sign In and Sign Up buttons',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SkilloraApp());
    await tester.pump();

    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Sign Up'), findsWidgets);

    // Tapping top-bar Sign In opens Sign In dialog
    await tester.tap(find.text('Sign In').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sign in to Skillora'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump(const Duration(milliseconds: 300));

    // Tapping top-bar Sign Up opens Create account dialog
    await tester.tap(find.text('Sign Up').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Create your Skillora account'), findsOneWidget);
  });

  testWidgets('Dashboard displays visible Upload Resume button',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SkilloraApp(initialRoute: AppRoute.discover));
    await tester.pump();

    expect(find.text('Upload Resume'), findsOneWidget);
  });
}
