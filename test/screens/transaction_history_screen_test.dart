import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_tracker/database/category_dao.dart';
import 'package:finance_tracker/database/expense_dao.dart';
import 'package:finance_tracker/database/income_dao.dart';
import 'package:finance_tracker/models/expense.dart';
import 'package:finance_tracker/models/income.dart';
import 'package:finance_tracker/screens/transaction_history_screen.dart';

import 'test_support.dart';

void main() {
  setUpAll(() => initScreenTestDatabase('history'));

  setUp(() async {
    await resetDatabase();
    final entertainment = (await CategoryDao().getAllCategories())
        .firstWhere((category) => category.name == 'Entertainment');
    final now = DateTime.now();
    await IncomeDao().insertIncome(
      Income(
        amount: 2400,
        date: now.subtract(const Duration(minutes: 1)),
        source: 'Paycheck',
        recurring: true,
      ),
    );
    await ExpenseDao().insertExpense(
      Expense(
        amount: 42.25,
        date: now,
        categoryId: entertainment.id!,
        note: 'Movie tickets',
      ),
    );
  });

  testWidgets('history shows income and expenses, and filters by type and search',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: TransactionHistoryScreen()),
    );
    await settleWithDatabase(tester);

    expect(find.text('Movie tickets'), findsOneWidget);
    expect(find.text('Paycheck'), findsOneWidget);
    expect(find.text('2 transactions'), findsOneWidget);

    await tester.tap(find.text('Income'));
    await tester.pump();
    expect(find.text('Paycheck'), findsOneWidget);
    expect(find.text('Movie tickets'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Entertainment');
    await tester.pump();
    expect(find.text('Movie tickets'), findsOneWidget);
    expect(find.text('Paycheck'), findsNothing);
  });

  testWidgets('category selection filters the history list', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: TransactionHistoryScreen()),
    );
    await settleWithDatabase(tester);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entertainment').last);
    await tester.pump();

    expect(find.text('Movie tickets'), findsOneWidget);
    expect(find.text('Paycheck'), findsNothing);
    expect(find.text('1 transaction'), findsOneWidget);
  });
}
