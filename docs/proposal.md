# Project Proposal: Budget Planner

**Course:** Mobile Application Development  
**Group Members:** *[Student 1 Name & Roll No.]*, *[Student 2 Name & Roll No.]*  
**Framework:** Flutter (Dart) — Android & iOS  
**Repository:** https://github.com/abdulsmeed-dev/budget-planner  
**Submission Deadline:** 31 December 2026  

---

## 1. Purpose & Problem Statement

Many university students and young professionals in Pakistan struggle to track everyday expenses across cash, bank transfers, and digital wallets. Without clear visibility into monthly spending, small recurring purchases quickly exceed student allowances or starting salaries. Additionally, students who buy software subscriptions, study materials, or online goods priced in foreign currencies (USD, GBP, EUR, AED) find it inconvenient to manually convert amounts into Pakistani Rupees (PKR).

**Budget Planner** is a cross-platform, offline-first mobile application designed to simplify personal finance tracking in **PKR** with automatic live multi-currency conversion, proactive budget alerts, and receipt photo capture.

## 2. Target Audience

- **University students** managing monthly stipends, hostel/transport costs, and food budgets.
- **Freelancers & young professionals** in Pakistan earning or spending in multiple currencies (USD/GBP/EUR/AED) while tracking household budgets in PKR.
- **Everyday mobile users** who prefer a fast, private, offline-capable expense tracker without linking sensitive bank credentials.

## 3. Core Features

1. **Local User Authentication:** Email and password sign-up/sign-in with salted SHA-256 password hashing stored securely on-device via SQLite, plus persistent login sessions.
2. **Income & Expense Tracking (CRUD):** Add, edit, delete, search, and filter transactions by category, type (income/expense), and date range.
3. **Budget Management & Safe-to-Spend Metric:** Set overall monthly and per-category spending limits in PKR, with color-coded progress indicators (green → amber at 80% → red at 100%) and a daily "Safe-to-Spend Today" estimate.
4. **Live Currency Conversion (External API):** Real-time exchange rates fetched from Open ExchangeRate-API (`https://open.er-api.com/v6/latest/PKR`) so users can record expenses in foreign currencies while automatically converting totals to PKR. Rates are cached in SQLite for offline reliability.
5. **Mobile-Specific Features:**
   - **Local Push Notifications:** Alerts when spending reaches 80% or 100% of a budget, plus optional daily reminders to log expenses.
   - **Camera & Gallery Receipt Capture:** Snap or attach receipt photos directly to any transaction for future reference.
6. **Visual Analytics & Export:** Interactive category donut chart and 6-month income vs. expense bar chart, plus one-tap CSV report export and sharing.
7. **Responsive Cross-Platform UI:** Material 3 design with light and dark theme support across Android and iOS screen sizes.

## 4. Technology Stack

| Component | Technology |
| :--- | :--- |
| **Framework & Language** | Flutter (`3.44.x`) / Dart (`3.12.x`) |
| **State Management** | `provider` |
| **Local Storage** | `sqflite`, `path`, `shared_preferences` |
| **Local Auth Security** | `crypto` (salted SHA-256 password hashing) |
| **External API** | `http` + Open ExchangeRate-API (`open.er-api.com`, free, no API key) |
| **Charts & Formatting** | `fl_chart`, `intl` |
| **Device Features** | `flutter_local_notifications`, `timezone`, `image_picker`, `path_provider` |
| **Report Export** | `csv`, `share_plus` |
| **Version Control** | Git & GitHub (feature-branch workflow with PRs from both students) |

## 5. Task Division

- **Student 1 (UI/UX & Navigation):** Design system & theming (light/dark), Onboarding & Auth UI, Dashboard, Transactions list & filters, Analytics charts, Settings UI, User Manual & screenshots.
- **Student 2 (Data, API & Mobile Services):** SQLite database schema & repositories, Auth & session logic, Currency API client & offline cache, Budget threshold engine, Notifications, Receipt storage, CSV export, unit tests & release build.

## 6. Expected Outcomes & Deliverables

By **31 December 2026**, the group will submit a public GitHub repository with clean source code and commit history, an installable Android release APK, iOS build/simulator instructions, technical documentation, a screenshot-illustrated user manual, and presentation slides for the final viva demonstration.

