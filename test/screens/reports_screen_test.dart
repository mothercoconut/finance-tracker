import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_tracker/database/category_dao.dart';
import 'package:finance_tracker/database/expense_dao.dart';
import 'package:finance_tracker/database/reports_dao.dart';
import 'package:finance_tracker/models/expense.dart';
import 'package:finance_tracker/screens/reports_screen.dart';

import 'test_support.dart';

void main() {
  setUpAll(() => initScreenTestDatabase('reports'));

  setUp(() async {
    await resetDatabase();
    final categories = await CategoryDao().getAllCategories();
    final rent = categories.firstWhere((category) => category.name == 'Rent');
    final entertainment =
        categories.firstWhere((category) => category.name == 'Entertainment');
    final now = DateTime.now();
    await ExpenseDao().insertExpense(
      Expense(amount: 1000, date: now, categoryId: rent.id!),
    );
    await ExpenseDao().insertExpense(
      Expense(amount: 75.50, date: now, categoryId: entertainment.id!),
    );
  });

  testWidgets('report shows spending summaries, categories, and monthly totals',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ReportsScreen(reportsDao: ReportsDao())),
    );
    await settleWithDatabase(tester);

    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Necessary spending'), findsOneWidget);
    expect(find.text('Discretionary spending'), findsOneWidget);
    expect(find.text('Total spending'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsNWidgets(2));
    expect(find.text(r'$75.50'), findsNWidgets(2));
    expect(find.text(r'$1,075.50'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Entertainment'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Monthly spending'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Monthly spending'), findsOneWidget);

    await tester.ensureVisible(find.text('All time'));
    await tester.tap(find.text('All time'));
    await settleWithDatabase(tester);
    expect(find.text('Total spending'), findsOneWidget);
    expect(find.text(r'$1,075.50'), findsOneWidget);
  });

  testWidgets('empty reports explain when the selected period has no expenses',
      (tester) async {
    await resetDatabase();
    await tester.pumpWidget(
      MaterialApp(home: ReportsScreen(reportsDao: ReportsDao())),
    );
    await settleWithDatabase(tester);

    expect(find.text('No spending recorded for this period yet.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Monthly spending'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Monthly spending'), findsOneWidget);
  });
}
