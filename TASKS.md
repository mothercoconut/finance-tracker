# Task list — Personal Finance Tracker
# Finance Tracker — project checklist

Team members: Trenton Hew, Vathana Sovann, and Allen Nicolini. Work is shared across the team; cards can be assigned jointly in Trello.

## Implemented in the project source

| Deliverable | Evidence |
|---|---|
| Flutter repository and local SQLite storage | `lib/database/`, `lib/models/` |
| Dashboard with starting balance and recent activity | `lib/screens/home_screen.dart`, `lib/screens/onboarding_screen.dart` |
| Income and expense entry with validation | `lib/screens/add_income_screen.dart`, `lib/screens/add_expense_screen.dart` |
| Category creation, editing, totals, and protected deletion | `lib/screens/categories_screen.dart` |
| Spending trends | `lib/screens/graphs_screen.dart` |
| Reports: category, necessary/discretionary, and monthly totals | `lib/screens/reports_screen.dart`, `lib/database/reports_dao.dart` |
| Full transaction history with search and filters | `lib/screens/transaction_history_screen.dart` |
| Automated analysis, tests, and Android build workflow | `.github/workflows/ci.yml` |
| Database, dashboard, category, onboarding, reports, and history tests | `test/` |
| Updated demonstration walkthrough | `docs/demo-script.md` |

## Before submission

- [ ] Run `flutter analyze` and resolve any findings.
- [ ] Run `flutter test` and confirm the full suite passes.
- [ ] Run `flutter build apk --debug` and confirm the Android package builds.
- [ ] Confirm the GitHub Actions run for the submitted commit is green.
- [ ] Record or attach the final app walkthrough video.
- [ ] Confirm the Trello board, repository, team names, and video are included in the submission.

## Data note

Amounts are stored as SQLite `REAL`/Dart `double`. This project keeps the existing schema for compatibility; integer cents would be a suitable future migration.
