# Project overview

## Personal Finance Tracker

A three-person Flutter application for entering income and expenses, tracking a starting balance, reviewing transaction history, and understanding spending by category and month.

## Technology

- Flutter 3.47.2 and Dart 3.13.2
- SQLite through `sqflite`
- `fl_chart` for spending trends
- GitHub Actions for analysis, tests, and Android debug builds

## Team

- Trenton Hew
- Vathana Sovann
- Allen Nicolini

## Project structure

The repository root contains `lib/`, `test/`, `docs/`, and `pubspec.yaml`. See [`TASKS.md`](TASKS.md) for the implementation checklist and [`docs/demo-script.md`](docs/demo-script.md) for the walkthrough.

## Local commands

```bash
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk --debug
```

The automated workflow is defined in `.github/workflows/ci.yml` and runs on pushes to `main` and pull requests targeting `main`.
