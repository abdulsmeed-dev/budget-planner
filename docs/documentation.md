# Technical Documentation — Budget Planner

**Course:** Mobile Application Development  
**Framework:** Flutter (`3.44.2`) / Dart (`3.12.2`)  
**Platforms:** Android & iOS  
**Currency:** PKR (Pakistani Rupee / `Rs.`)  
**Repository:** https://github.com/abdulsmeed-dev/budget-planner  
**Deadline:** 31 December 2026  

---

## 1. Introduction

**Budget Planner** is a simple, offline-first personal finance mobile application designed for Pakistani university students and young professionals. Users can sign up locally, record daily income and expenses exclusively in **PKR (`Rs.`)**, attach receipt photos using the camera or gallery, set monthly budgets with automatic **80% / 100% alert notifications**, view spending charts, export CSV reports, and check Pakistan's latest annual inflation rate fetched from the **World Bank API**.

### Key Objectives
- Provide a clean, easy-to-use PKR expense tracker requiring no bank login or cloud setup.
- Demonstrate core mobile concepts: local auth, SQLite CRUD, REST API integration with offline cache, local notifications, camera access, charts, and cross-platform UI.
- Keep the codebase simple, modular, and easy to understand and maintain.

---

## 2. Architecture

The app follows a simple **feature-based layered architecture** using `Provider` for state management:

```mermaid
flowchart TD
    UI["Screens & Reusable Widgets"] --> AppP["AppProvider (Theme, Splash, Tab, API)"]
    UI --> AuthP["AuthProvider"]
    UI --> BudgetP["BudgetProvider"]
    AuthP --> AuthS["AuthService (SHA-256 + Session)"]
    BudgetP --> DB["DatabaseHelper (SQLite)"]
    BudgetP --> Notif["NotificationService"]
    UI --> Receipt["ReceiptService (Camera/Gallery)"]
    UI --> Export["ExportService (CSV + Share)"]
    AppP --> Prefs["SharedPreferences"]
    AppP --> Inflation["InflationService (World Bank API)"]
    AuthS --> DB
    AuthS --> Prefs["SharedPreferences"]
    Inflation --> Prefs
    Inflation -.-> WB["api.worldbank.org"]
```

### Why This Design?
- **Separation of concerns:** UI screens never run raw SQL or HTTP requests directly.
- **Offline-first:** All user data lives locally in SQLite; the World Bank inflation value is cached in `SharedPreferences`.
- **Easy to test:** Pure formatting, password hashing, model mapping, and CSV generation live outside widgets and are covered by unit tests.

---

## 3. Local Database Schema (SQLite)

Managed by `DatabaseHelper` (`lib/services/database_helper.dart`) in `budget_planner.db`:

```mermaid
erDiagram
    USERS ||--o{ TRANSACTIONS : owns
    USERS ||--o{ BUDGETS : sets
    USERS {
        int id PK
        string name
        string email UK
        string password_hash
    }
    TRANSACTIONS {
        int id PK
        int user_id FK
        string title
        real amount
        string type "income | expense"
        string category
        string date "YYYY-MM-DD"
        string note
        string receipt_path
    }
    BUDGETS {
        int id PK
        int user_id FK
        string category "Overall or category"
        real monthly_limit
        string month_year "YYYY-MM"
    }
```

### Password Security
- Plain-text passwords are never stored.
- `AuthService.hashPassword(email, password)` computes SHA-256 over `"<email_lowercase>:<password>"` using the `crypto` package.
- Active login session (`logged_in_user_id`) and dark mode preference (`is_dark_mode`) are persisted with `shared_preferences`.

---

## 4. External API Integration

- **Provider:** World Bank Open Data API (free, HTTPS, no API key required, no foreign currencies)
- **Endpoint:**
  ```
  https://api.worldbank.org/v2/country/PK/indicator/FP.CPI.TOTL.ZG?format=json&per_page=5
  ```
- **Implementation:** `InflationService` (`lib/services/inflation_service.dart`) makes one `http.get` call with an 8-second timeout, parses the JSON list `[metadata, records]`, selects the most recent non-null annual CPI record (e.g., `2025: 3.55%`), and caches `year` and `rate` in `SharedPreferences`.
- **Offline Fallback:** If the request fails or the device is offline, the cached value is displayed with a `(cached)` label.

---

## 5. Mobile-Specific Features

1. **Local Push Notifications (`flutter_local_notifications`):**
   - Triggered automatically inside `BudgetProvider` whenever a new expense pushes spending past **80% (Warning)** or **100% (Exceeded)** of the `Overall` or category monthly budget.
   - Android uses `POST_NOTIFICATIONS` permission + core library desugaring (`desugar_jdk_libs:2.1.4`).
   - iOS sets `UNUserNotificationCenter.current().delegate` in `ios/Runner/AppDelegate.swift` so banners appear even while the app is open.
2. **Camera & Gallery Receipt Attachment (`image_picker` + `path_provider`):**
   - Users can snap a receipt photo with the camera or pick one from the gallery when adding/editing a transaction.
   - Images are copied into the app's documents directory (`receipts/`) so references stay valid across app restarts.
3. **CSV Export & Native Share Sheet (`csv` + `share_plus`):**
   - Exports all transactions in PKR to `budget_planner_pkr_report.csv` and opens the OS share sheet.

---

## 6. Project Code Structure

```text
lib/
├── main.dart                                # App entry point, MultiProvider, theme, splash & auth routing
├── core/
│   ├── constants.dart                       # PKR currency symbol, categories, World Bank URL
│   ├── formatters.dart                      # PKR amount (`Rs. 12,500`) and date formatting
│   └── theme.dart                           # Material 3 light & dark themes (teal #0D9488)
├── models/
│   ├── user_model.dart                      # User entity + SQLite map helpers
│   ├── transaction_model.dart               # Transaction entity + SQLite map helpers
│   └── budget_model.dart                    # Budget entity + SQLite map helpers
├── providers/
│   ├── app_provider.dart                    # Theme, splash timer, bottom tab & World Bank API state
│   ├── auth_provider.dart                   # Session & auth form state (no setState)
│   └── budget_provider.dart                 # Transactions, budgets, filters, form & alerts (no setState)
├── services/
│   ├── database_helper.dart                 # SQLite singleton & CRUD queries
│   ├── auth_service.dart                    # Local registration, login & SHA-256 hashing
│   ├── inflation_service.dart               # World Bank GET call & offline cache
│   ├── notification_service.dart            # Budget alert notifications
│   ├── receipt_service.dart                 # Camera/gallery picker & local file copy
│   └── export_service.dart                  # CSV builder & native share sheet
├── screens/
│   ├── splash_screen.dart                   # Branded teal splash screen
│   ├── auth/
│   │   ├── login_screen.dart                # Email/password login form
│   │   └── signup_screen.dart               # Account registration form
│   ├── home/
│   │   ├── main_shell.dart                  # Bottom NavigationBar (4 tabs)
│   │   └── home_screen.dart                 # PKR balance, budget bar, inflation card, recent items
│   ├── transactions/
│   │   ├── transactions_screen.dart         # Search, filter chips, swipe-to-delete
│   │   ├── transaction_detail_screen.dart   # Read-only detail view, receipt zoom, edit/delete
│   │   └── add_transaction_screen.dart      # Add/edit form + receipt photo picker
│   ├── budgets/
│   │   └── budgets_screen.dart              # Set Overall/category limits + Safe-to-Spend card
│   └── reports/
│       └── reports_screen.dart              # Category pie chart, CSV export, dark mode, logout
└── widgets/
    ├── inflation_card.dart                  # World Bank API info card
    └── transaction_tile.dart                # Reusable PKR transaction row
```

---

## 7. Testing Summary

- **Static analysis:** `flutter analyze` → **No issues found**.
- **Automated unit tests (`test/widget_test.dart`):**
  1. `AppFormatters.formatPkr` formats positive, zero, and negative PKR amounts with commas.
  2. `AppFormatters.toIsoDate` and `toMonthKey` produce valid `YYYY-MM-DD` / `YYYY-MM` keys.
  3. `AuthService.hashPassword` is deterministic, case-insensitive on email, and salted per user.
  4. `TransactionModel` and `BudgetModel` round-trip accurately through SQLite maps.
  5. `ExportService.buildCsv` generates valid CSV headers and PKR rows.
- **Android Build Verification:** Debug & release APKs built cleanly with Gradle on Android SDK 36 (`flutter_local_notifications: ^22.3.3`, core library desugaring enabled).
- **Manual Test Checklist (Run on Device):**
  - Sign up → force-close app → reopen (session persists) → log out → log back in.
  - Add income and expense in PKR with and without receipt photo (Camera & Gallery).
  - Edit and swipe-to-delete a transaction; verify Home balance updates immediately.
  - Set an `Overall` budget (e.g., `Rs. 1,000`) and log an `Rs. 850` expense → verify 80% warning notification; add `Rs. 200` more → verify 100% exceeded notification.
  - Toggle Airplane Mode and refresh the World Bank card → verify `(cached)` fallback.
  - Check Pie Chart and export CSV from the Reports tab.
  - Toggle Dark Mode and restart app → verify theme preference persists.

---

## 8. Build & Run Instructions

### Prerequisites
- Flutter SDK `>= 3.44` (Dart `>= 3.12`)
- Android Studio / Android SDK 36 (for Android emulator or APK builds)
- macOS + Xcode (for iOS Simulator / iPhone builds)

### Android (Run & Build APK)
```bash
git clone https://github.com/abdulsmeed-dev/budget-planner.git
cd budget-planner
flutter pub get
flutter run
# Build installable release APK:
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

> **Windows Note:** `android/gradle.properties` includes `kotlin.incremental=false` to prevent Kotlin incremental cache errors when the project and Pub cache sit on different drives (e.g., `F:` vs `C:`).

### iOS (Run on macOS + Xcode)
```bash
git clone https://github.com/abdulsmeed-dev/budget-planner.git
cd budget-planner
flutter pub get
cd ios && pod install && cd ..
flutter run -d ios
```
*(The `ios/Podfile` is generated automatically on first macOS run. Camera capture requires a physical iPhone; the iOS Simulator supports Gallery selection.)*

