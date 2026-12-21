# Viva Presentation Slides Outline — Budget Planner (12 Slides)

Use this outline to create your PowerPoint / Google Slides / Canva presentation. Keep each slide concise and attach real screenshots from `docs/screenshots/`.

---

### Slide 1: Title Slide
- **Title:** Budget Planner — Personal Finance Tracker (PKR)
- **Subtitle:** Mobile Application Development Project
- **Group Members:** *[Student 1 Name & Roll No.]* | *[Student 2 Name & Roll No.]*
- **Repo:** `github.com/abdulsmeed-dev/budget-planner`

### Slide 2: Problem Statement & Motivation
- University students struggle to track daily cash/digital spending in PKR.
- Small unmonitored expenses quickly exceed monthly allowances.
- Existing finance apps are often cluttered, paid, or require bank logins.
- **Goal:** A simple, private, offline-first PKR budget planner.

### Slide 3: Target Audience & Core Use Case
- Pakistani university students managing monthly stipends/hostel expenses.
- Young professionals tracking personal budgets without linking bank accounts.

### Slide 4: Key Features Overview
- Local Email/Password Authentication (offline & secure)
- Income & Expense CRUD in PKR (`Rs.`) with search & filters
- Monthly `Overall` & Category Budgets + **Safe-to-Spend Today**
- Local Push Notifications (80% warning / 100% exceeded)
- Receipt Photo Capture (Camera & Gallery)
- Live Pakistan Inflation Card (World Bank API, offline cache)
- Category Pie Chart (`fl_chart`), CSV Export & Share, Light/Dark Mode

### Slide 5: Technology Stack
- **Framework:** Flutter `3.44.2` / Dart `3.12.2` (Android & iOS)
- **State:** `provider`
- **Storage:** `sqflite` + `shared_preferences`
- **Security:** `crypto` (salted SHA-256)
- **API:** `http` → World Bank Open Data API (free, no key)
- **Device Features:** `flutter_local_notifications`, `image_picker`, `path_provider`
- **Charts & Export:** `fl_chart`, `intl`, `csv`, `share_plus`

### Slide 6: App Architecture & Database Schema
- Paste the two Mermaid diagrams from `docs/documentation.md` (or draw clean boxes):
  - **UI → Provider → Services → SQLite / SharedPreferences / World Bank API**
  - **3 SQLite Tables:** `users`, `transactions`, `budgets`

### Slide 7: External API Integration (World Bank)
- **Endpoint:** `https://api.worldbank.org/v2/country/PK/indicator/FP.CPI.TOTL.ZG?format=json&per_page=5`
- Returns Pakistan's latest annual CPI inflation rate (e.g., `2025: 3.55%`) — no API key, no foreign currencies.
- Cached in `SharedPreferences` so the card still works offline.

### Slide 8: Mobile-Specific Features
- **Local Notifications:** Automatically fires when spending crosses 80% or 100% of a budget (Android desugaring + iOS `UNUserNotificationCenter` delegate).
- **Camera & Gallery Receipts:** Copies photos into app documents folder so attachments persist safely.

### Slide 9: UI Screenshots Showcase
- Side-by-side screenshots: Splash, Login, Home Dashboard, Add Transaction (with receipt), Budgets, Reports Pie Chart.

### Slide 10: Testing, Challenges & Fixes
- **Automated Tests:** 5 unit tests passing (`AppFormatters`, `AuthService`, Models, CSV export) + `flutter analyze` clean.
- **Real Challenges Solved:**
  1. `flutter_local_notifications` v23 required Android SDK 37 (`android-37.0` folder mismatch) → pinned to `^22.3.3` (`compileSdk 36`).
  2. Enabled core library desugaring in Gradle for Android notification support.
  3. Cross-drive Windows Kotlin incremental cache error (`C:` vs `F:`) → `kotlin.incremental=false`.
  4. Added iOS foreground notification delegate in `AppDelegate.swift`.

### Slide 11: Team Collaboration & Git Workflow
- **Student 1:** UI/UX, theming, Auth screens, Home, History, Budgets & Reports UI, User Manual & screenshots.
- **Student 2:** SQLite schema, Auth hashing/session, World Bank API, Notifications, Receipt storage, CSV export, unit tests & APK build.
- Clean Git commit history on `github.com/abdulsmeed-dev/budget-planner`.

### Slide 12: Live Demo Plan & Learnings
- **5-Step Demo Flow:**
  1. Open app (Splash) → Sign up / Log in
  2. Show Home balance + World Bank Pakistan Inflation card
  3. Set `Overall` budget (`Rs. 1,000`) → Add `Rs. 850` expense with receipt → show 80% alert
  4. Show History search/filter & Reports Pie Chart + CSV Export
  5. Toggle Dark Mode
- **Future Scope:** Cloud backup/sync, recurring monthly expenses, daily reminder scheduler, biometric lock.

