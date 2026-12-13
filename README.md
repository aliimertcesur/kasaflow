# KasaFlow

<p>
  <a href="https://github.com/aliimertcesur/kasaflow/actions/workflows/ci.yml"><img src="https://github.com/aliimertcesur/kasaflow/actions/workflows/ci.yml/badge.svg" alt="Flutter CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-teal.svg" alt="License: MIT" /></a>
  <a href="https://pub.dev/packages/very_good_analysis"><img src="https://img.shields.io/badge/style-very__good__analysis-B22C89.svg" alt="Style: very good analysis" /></a>
</p>

**KasaFlow** is an offline-first personal finance and budget tracker built with **Flutter**, **Riverpod**, and **Drift (SQLite)** following **Feature-First Clean Architecture**.

## Key Engineering Highlights

- **Minor-Unit Monetary Precision (`amountInCents`):** Stores all monetary values as integer minor units in SQLite rather than floating-point numbers, preventing IEEE-754 rounding errors across balance aggregations.
- **Feature-First Clean Architecture:** Enforces strict dependency boundaries between pure Dart `domain` contracts (`abstract interface class`), `data` repositories (Drift SQLite), and reactive `presentation` state (Riverpod).
- **Multi-Platform Persistence Adapter:** Runs native Drift SQLite on a background isolate (`dart:ffi`) for iOS, Android, and Desktop while compiling seamlessly to Web via conditional platform factories.
- **Automated Quality Gate:** Every Pull Request runs formatting checks, strict static analysis (`very_good_analysis`), in-memory SQLite unit tests, and widget tests via **GitHub Actions CI**.

## Project Structure

```text
lib/
├── core/
│   ├── database/          # Drift SQLite schema v1 & tables
│   ├── router/            # Declarative routing with GoRouter
│   ├── theme/             # Material 3 Light & Dark themes
│   └── utils/             # Currency & date formatters
├── features/
│   ├── transactions/
│   │   ├── data/          # DriftTransactionRepository implementation
│   │   ├── domain/        # Pure entities & TransactionRepository contract
│   │   └── presentation/  # Riverpod providers, dashboard & bottom sheet
│   ├── budgets/           # Category budget caps (upcoming)
│   └── analytics/         # Interactive spending charts (upcoming)
└── main.dart
```

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| Framework | Flutter & Dart |
| State Management | `flutter_riverpod` |
| Local Database | `drift` & `sqlite3_flutter_libs` |
| Navigation | `go_router` |
| Charts & Formatting | `fl_chart`, `intl` |
| Testing & Linting | `flutter_test`, `very_good_analysis`, GitHub Actions CI |

## Getting Started

```bash
# Install dependencies
flutter pub get

# Generate Drift database code
dart run build_runner build

# Run static analysis & automated test suite
flutter analyze
flutter test

# Run on connected mobile/desktop device or local web server
flutter run
```

## Roadmap

- [x] Feature-First Clean Architecture & GitHub Actions CI pipeline
- [x] Drift (SQLite) persistence layer & in-memory SQLite unit tests
- [x] Reactive Net Balance dashboard, transaction creation & deletion flow
- [ ] Monthly category filter & interactive `fl_chart` spending breakdown
- [ ] Category budget limits with threshold progress indicators
- [ ] One-tap CSV transaction export

## License

Released under the [MIT License](LICENSE).
