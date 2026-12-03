import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_tracker/database/settings_dao.dart';
import 'package:finance_tracker/screens/onboarding_screen.dart';

import 'test_support.dart';

void main() {
  setUpAll(() => initScreenTestDatabase('onboarding'));

  setUp(() => resetDatabase());

  testWidgets('first-run setup saves starting values and opens dashboard',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: OnboardingScreen(settingsDao: SettingsDao())),
    );
    await settleWithDatabase(tester);

    await tester.enterText(find.byType(TextFormField).at(0), '1250.50');
    await tester.enterText(find.byType(TextFormField).at(1), '3200');
    await tester.tap(find.text('Save and continue'));
    await settleWithDatabase(tester);

    final settings = await readFromDatabase(tester, () async {
      final dao = SettingsDao();
      return (
        complete: await dao.isOnboardingComplete(),
        startingBalance: await dao.getStartingBalance(),
        monthlyIncome: await dao.getMonthlyIncome(),
      );
    });
    expect(settings.complete, isTrue);
    expect(settings.startingBalance, 1250.50);
    expect(settings.monthlyIncome, 3200);
    expect(find.text('Finance Tracker'), findsOneWidget);
    expect(find.text(r'$1,250.50'), findsOneWidget);
  });

  testWidgets('starting balance rejects non-numeric input', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: OnboardingScreen(settingsDao: SettingsDao())),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'not money');
    await tester.tap(find.text('Save and continue'));
    await tester.pump();

    expect(find.text('Enter a valid amount'), findsOneWidget);
    expect(await readFromDatabase(tester, () => SettingsDao().isOnboardingComplete()),
        isFalse);
  });
}
