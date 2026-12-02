# Finance Tracker

A simple personal finance app for recording income and expenses, reviewing your current balance, and seeing how necessary spending compares with your overall spending.

[![CI](https://github.com/mothercoconut/finance-tracker/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/mothercoconut/finance-tracker/actions/workflows/ci.yml)

## What it does

- **Dashboard:** View your current balance and recent activity.
- **Record income:** Save an amount, source, date, and whether the income is recurring or one-time.
- **Record expenses:** Save an amount, category, date, and optional note. Mark spending as necessary or discretionary.
- **Manage categories:** Create and rename categories, review their totals, and prevent deletion of categories that are still used by expenses.
- **View trends:** Compare the running balance with all expenses against the balance with necessary expenses only.
- **Review reports:** Compare necessary and discretionary spending, inspect totals by category, and review the last six months of expenses.
- **Search transaction history:** Browse all saved income and expenses, then filter by transaction type, category, dates, or a text search.
- **First-run setup:** Enter an existing starting balance and optional expected monthly income before using the dashboard.

Transactions are stored locally in SQLite on the device. The app does not require an account or a remote service.

## Built with

- Flutter and Dart
- SQLite using `sqflite`
- `fl_chart` for the trends chart
- GitHub Actions for automated analysis, tests, and Android builds

## Run locally

### Requirements

- Flutter **3.47.2** (stable)
- Dart **3.13.2**
- Android SDK and Java 21 for Android builds

### Start the app

From the repository root:

```bash
flutter pub get
flutter run
```

### Verify and build

```bash
flutter analyze
flutter test
flutter build apk --debug
```

GitHub Actions runs these checks on pushes to `main` and pull requests targeting `main`.

## Project layout

```text
lib/
  database/   SQLite database and data access
  models/     Income, expense, and category models
  screens/    Setup, dashboard, entry forms, categories, reports, history, and trends
  widgets/    Shared UI helpers
test/         Database and widget tests
docs/         Demo walkthrough script
```

## Team

- **Trenton Hew**
- **Vathana Sovann**
- **Allen Nicolini**

## Demo

The repository includes a [demo walkthrough script](docs/demo-script.md) to guide a short app demonstration.
