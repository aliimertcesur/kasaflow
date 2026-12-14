# KasaFlow

<p>
  <a href="https://aliimertcesur.github.io/kasaflow/"><img src="https://img.shields.io/badge/Live_Demo-Try_in_Browser-0D9488.svg" alt="Live Demo" /></a>
  <a href="https://github.com/aliimertcesur/kasaflow/actions/workflows/ci.yml"><img src="https://github.com/aliimertcesur/kasaflow/actions/workflows/ci.yml/badge.svg" alt="Flutter CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-teal.svg" alt="License: MIT" /></a>
  <a href="https://pub.dev/packages/very_good_analysis"><img src="https://img.shields.io/badge/style-very__good__analysis-B22C89.svg" alt="Style: very good analysis" /></a>
</p>

**KasaFlow** is an offline-first personal finance and budget tracker built with **Flutter**, **Riverpod**, and **Drift (SQLite)** following **Feature-First Clean Architecture**.

## App Preview

| Transactions Dashboard | Monthly Budgets | Spending Analytics (`fl_chart`) |
| :---: | :---: | :---: |
| <img src="docs/screenshots/dashboard.heic" width="280" alt="Transactions Dashboard" /> | <img src="docs/screenshots/budgets.heic" width="280" alt="Monthly Budgets" /> | <img src="docs/screenshots/analytics.heic" width="280" alt="Spending Analytics" /> |

## Key Engineering Highlights

- **Minor-Unit Monetary Precision (`amountInCents`):** Stores all monetary values as integer minor units in SQLite rather than floating-point numbers, preventing IEEE-754 rounding errors across balance aggregations.
- **Feature-First Clean Architecture:** Enforces strict dependency boundaries between pure Dart `domain` contracts (`abstract interface class`), `data` repositories (Drift SQLite), and reactive `presentation` state (Riverpod).
- **Multi-Platform Persistence Adapter:** Runs native Drift SQLite on a background isolate (`dart:ffi`) for iOS, Android, and Desktop while compiling seamlessly to Web via conditional platform factories.
- **Automated Quality Gate:** Every Pull Request runs formatting checks, strict static analysis (`very_good_analysis`), in-memory SQLite unit tests, and widget tests via **GitHub Actions CI**.

## Project Structure

```text
lib/
├── core/
│   ├── database/          # Drift SQLite schema v1 & platform repository bundle
│   ├── router/            # GoRouter & 3-tab Material 3 NavigationBar shell
│   ├── theme/             # Material 3 Light & Dark themes
│   └── utils/             # Currency, date formatters & RFC-4180 CSV exporter
├── features/
│   ├── transactions/      # Reactive dashboard, creation sheet & CSV export
│   ├── budgets/           # Category monthly caps & threshold progress bars
│   └── analytics/         # Savings rate & fl_chart spending donut breakdown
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

# Run static analysis & automated test suite (12 tests)
flutter analyze
flutter test

# Run on connected mobile/desktop device or local web server
flutter run
```

## Roadmap

- [x] Feature-First Clean Architecture & GitHub Actions CI pipeline
- [x] Drift (SQLite) persistence layer & in-memory SQLite unit tests
- [x] Reactive Net Balance dashboard, transaction creation & deletion flow
- [x] Interactive `fl_chart` category spending breakdown & savings rate
- [x] Category budget limits with warning/over-limit threshold indicators
- [x] One-tap RFC-4180 CSV transaction export

## License

Released under the [MIT License](LICENSE).
