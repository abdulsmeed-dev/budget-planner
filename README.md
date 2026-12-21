# Budget Planner

An offline-first cross-platform **Personal Finance & Budget Tracker** built with **Flutter**, developed for the **Mobile Application Development** course project. Exclusively designed for **PKR (Pakistani Rupee / Rs.)** budgeting, with live **Pakistan CPI inflation insights** powered by the World Bank API.

> **Repository:** https://github.com/abdulsmeed-dev/budget-planner  
> **Deadline:** 31 December 2026

## Planned Features

- **Local Authentication:** Sign-up, sign-in, logout, and persistent sessions with salted SHA-256 hashing in SQLite (`sqflite` + `crypto` + `shared_preferences`).
- **PKR Income & Expense CRUD:** Track transactions exclusively in PKR (`Rs.`) with categories, notes, dates, search, and filters.
- **Monthly & Category Budgets:** Track overall and per-category limits in PKR with progress indicators and a daily **Safe-to-Spend** calculator.
- **Pakistan Inflation Insights (External API):** Live annual Pakistan CPI inflation data from the [World Bank Open Data API](https://api.worldbank.org/v2/country/PK/indicator/FP.CPI.TOTL.ZG?format=json&per_page=6) (free, no API key required) with SQLite caching for offline use and purchasing-power budget estimates.
- **Push Notifications (Mobile Feature):** Local budget alerts (80% warning & 100% limit reached) and optional daily expense reminders.
- **Receipt Camera Integration (Mobile Feature):** Capture or attach receipt images from the camera or gallery.
- **Analytics & Export:** Interactive spending charts (`fl_chart`), inflation trend chart, and CSV report sharing.
- **Light & Dark Mode:** Clean Material 3 UI responsive across Android and iOS.

## Tech Stack

- **Framework:** Flutter `3.44.2` / Dart `3.12.2`
- **State Management:** `provider`
- **Local Storage:** `sqflite`, `path`, `shared_preferences`
- **Networking / API:** `http` → World Bank Pakistan CPI Inflation API
- **Charts & Formatting:** `fl_chart`, `intl`
- **Notifications & Camera:** `flutter_local_notifications`, `timezone`, `image_picker`, `path_provider`
- **Export:** `csv`, `share_plus`

## Folder Structure

```text
budget-planner/
├── docs/
│   ├── proposal.md        # 1-page project proposal
│   └── screenshots/       # App screenshots for manual & slides
├── lib/
│   ├── core/              # Constants (PKR-only), themes, formatters, helpers
│   ├── models/            # Data models (User, Transaction, Budget, InflationEntry)
│   ├── providers/         # ChangeNotifier state providers
│   ├── screens/           # Feature screens (auth, dashboard, transactions, budgets, analytics, settings)
│   ├── services/          # SQLite DB, auth, inflation API, notifications, receipts, CSV export
│   └── widgets/           # Reusable UI components
└── test/                  # Unit and widget tests
```

## Getting Started

### Prerequisites
- Flutter SDK `>= 3.44` (Dart `>= 3.12`)
- Android Studio / Android SDK (for Android emulator or APK builds)
- macOS + Xcode (for iOS Simulator / iOS device builds)

### Run Locally
```bash
git clone https://github.com/abdulsmeed-dev/budget-planner.git
cd budget-planner
flutter pub get
flutter run
```

### Build Android APK
```bash
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

### Build / Run on iOS (macOS + Xcode)
```bash
cd ios
pod install
cd ..
flutter run -d ios
```
For an archive build, open `ios/Runner.xcworkspace` in Xcode, select a signing team, and run **Product → Archive**.

## Team & Git Workflow

- `main`: stable, tested branch for milestones and submission
- `dev`: integration branch
- `feat/*`: feature branches split equitably between **Student 1 (UI/UX & Navigation)** and **Student 2 (Data, API & Mobile Services)**

## Documentation

- [Project Proposal](docs/proposal.md)
