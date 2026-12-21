# Budget Planner

An offline-first cross-platform **Personal Finance & Budget Tracker** built with **Flutter**, developed for the **Mobile Application Development** course project. Exclusively designed for **PKR (Pakistani Rupee / Rs.)** budgeting, with a simple **Pakistan inflation card** powered by the World Bank API.

> **Repository:** https://github.com/abdulsmeed-dev/budget-planner  
> **Deadline:** 31 December 2026

## Features

- **Branded Splash Screen:** Teal `#0D9488` splash screen with matching Android launch background.
- **Local Authentication:** Sign-up, sign-in, logout, and persistent sessions with email-salted SHA-256 hashing in SQLite (`sqflite` + `crypto` + `shared_preferences`).
- **PKR Income & Expense CRUD:** Add, edit, delete (swipe or button), search, and filter transactions exclusively in PKR (`Rs.`).
- **Monthly & Category Budgets:** Set `Overall` and per-category monthly limits in PKR with color-coded progress bars and a daily **Safe-to-Spend Today** estimate.
- **Push Notifications (Mobile Feature):** Local budget alerts automatically triggered when spending reaches **80%** or **100%** of a limit.
- **Receipt Camera Integration (Mobile Feature):** Capture or attach receipt images from the camera or gallery.
- **Pakistan Inflation Card (External API):** Simple `GET` call to the [World Bank Open Data API](https://api.worldbank.org/v2/country/PK/indicator/FP.CPI.TOTL.ZG?format=json&per_page=5) (free, no API key) cached in `SharedPreferences` for offline use.
- **Reports & Export:** Category breakdown pie chart (`fl_chart`), one-tap CSV export & share (`csv` + `share_plus`), and persistent **Light & Dark Mode**.

## Tech Stack

- **Framework:** Flutter `3.44.2` / Dart `3.12.2`
- **State Management:** `provider`
- **Local Storage:** `sqflite`, `path`, `shared_preferences`
- **Networking / API:** `http` → World Bank Pakistan CPI Inflation API
- **Charts & Formatting:** `fl_chart`, `intl`
- **Notifications & Camera:** `flutter_local_notifications` (`^22.3.3`), `image_picker`, `path_provider`
- **Export:** `csv`, `share_plus`

## Folder Structure

```text
budget-planner/
├── docs/
│   ├── Budget_Planner_Proposal.docx      # 1-page proposal (Word)
│   ├── Budget_Planner_Documentation.docx # Technical documentation (Word)
│   ├── Budget_Planner_User_Manual.docx   # User manual with screenshots (Word)
│   ├── Budget_Planner_Presentation.pptx  # 12-slide viva presentation (PowerPoint)
│   ├── proposal.md                       # 1-page proposal (Markdown)
│   ├── documentation.md                  # Technical docs (Markdown)
│   ├── user_manual.md                    # User manual (Markdown)
│   ├── slides_outline.md                 # Slides outline (Markdown)
│   └── screenshots/                      # Cropped app screenshots
├── lib/
│   ├── core/              # Constants (PKR-only), themes, formatters
│   ├── models/            # Data models (User, Transaction, Budget)
│   ├── providers/         # ChangeNotifier providers (Auth, Budget)
│   ├── screens/           # Splash, auth, home, transactions, budgets, reports
│   ├── services/          # SQLite DB, auth, inflation API, notifications, receipts, CSV
│   └── widgets/           # Reusable UI widgets
└── test/                  # Automated unit tests
```

## Getting Started

### Prerequisites
- Flutter SDK `>= 3.44` (Dart `>= 3.12`)
- Android Studio / Android SDK 36 (for Android emulator or APK builds)
- macOS + Xcode (for iOS Simulator / iOS device builds)

### Run Locally
```bash
git clone https://github.com/abdulsmeed-dev/budget-planner.git
cd budget-planner
flutter pub get
flutter run
```

### Run Tests & Analyzer
```bash
flutter analyze
flutter test
```

### Build Android APK
```bash
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

> **Note:** `android/gradle.properties` sets `kotlin.incremental=false` so Windows builds work reliably even when the project and Pub cache are on different drives.

### Build / Run on iOS (macOS + Xcode)
```bash
cd ios
pod install
cd ..
flutter run -d ios
```
For an archive build, open `ios/Runner.xcworkspace` in Xcode, select a signing team, and run **Product → Archive**. Foreground notification support is configured in `ios/Runner/AppDelegate.swift`.

## Documentation

- **Word & PowerPoint (Ready to Submit):**
  - [Project Proposal (DOCX)](docs/Budget_Planner_Proposal.docx)
  - [Technical Documentation (DOCX)](docs/Budget_Planner_Documentation.docx)
  - [User Manual with Screenshots (DOCX)](docs/Budget_Planner_User_Manual.docx)
  - [Viva Presentation Slides (PPTX)](docs/Budget_Planner_Presentation.pptx)
- **Markdown Sources:**
  - [proposal.md](docs/proposal.md) | [documentation.md](docs/documentation.md) | [user_manual.md](docs/user_manual.md) | [slides_outline.md](docs/slides_outline.md)
