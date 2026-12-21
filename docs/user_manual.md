# User Manual — Budget Planner (PKR)

Welcome to **Budget Planner**, a simple mobile app to track your income, expenses, and monthly budgets in **PKR (`Rs.`)**.

---

## 1. Launch & Splash Screen
When you open the app, a teal **Budget Planner** splash screen appears briefly while the app checks if you are already logged in.

![Splash Screen](screenshots/01_splash.png)

---

## 2. Create an Account & Log In
1. On first launch, tap **"Don't have an account? Sign Up"**.
2. Enter your **Full Name**, **Email**, and a **Password** (minimum 6 characters).
3. Tap **Sign Up** to create your private local account and open the Home screen.
4. Next time you open the app, you stay logged in automatically until you tap **Log Out**.

![Login Screen](screenshots/02_login.png)

![Sign Up Screen](screenshots/02b_signup.png)

---

## 3. Home Dashboard
The **Home** tab shows an instant overview of your finances:
- **Current Balance (PKR):** Total Income minus Total Expense.
- **Monthly Budget bar** (once an `Overall` limit is set): Green (< 80%), Amber (80–99%), Red (100%+).
- **Pakistan Inflation Card:** Shows Pakistan's latest annual CPI inflation rate from the World Bank API. Tap the refresh icon to update (works offline with cached data).
- **Recent Transactions:** Your 5 latest entries; tap any item to open its **Transaction Details** page.
- **`+` button:** Quickly add a new transaction.

![Home Dashboard](screenshots/03_home.png)

---

## 4. Add or Edit a Transaction
1. Tap the **`+`** button on **Home** or **History**.
2. Choose **Expense** or **Income**.
3. Enter a **Title** (e.g., *Lunch*, *Bus fare*, *Allowance*) and **Amount in PKR**.
4. Pick a **Category**, **Date**, and optional **Note**.
5. *(Optional)* Tap **Camera** to snap a receipt photo or **Gallery** to attach an existing photo. Tap **X** to remove it.
6. Tap **Save Transaction**.
7. To view, edit, or delete later, tap any transaction to open **Transaction Details** (where you can also tap the receipt photo to zoom in, tap **Edit Transaction**, or tap **Delete Transaction**).

![Add Transaction](screenshots/04_add_transaction.png)

---

## 5. History (Search & Filter)
Open the **History** tab to browse all saved transactions:
- Type in the **Search** bar to filter by title or category.
- Use the **All**, **Income**, and **Expense** chips to narrow the list.
- **Swipe left** on any transaction to delete it immediately.
- Transactions with an attached receipt show a small photo icon.

![Transactions History](screenshots/05_history.png)

![Transaction Details](screenshots/05b_transaction_detail.png)

---

## 6. Budgets & Alerts
Open the **Budgets** tab to control your monthly spending:
1. Tap **Set Limit**.
2. Choose **Overall** (total monthly spending) or a specific category (e.g., *Food & Dining*).
3. Enter your monthly limit in **PKR** and tap **Save**.
4. When an `Overall` budget is set, a **Safe to Spend Today** card shows how much you can spend per remaining day of the month.
5. **Automatic Alerts:** When an expense pushes your spending to **80%** or **100%** of a budget limit, the app sends a local notification alert.

![Budgets Screen](screenshots/06_budgets.png)

---

## 7. Reports & Settings
Open the **Reports** tab to view analytics and manage settings:
- **Spending Breakdown Pie Chart:** Shows percentage and PKR totals per expense category for the current month.
- **Export Transactions (CSV):** Tap to generate `budget_planner_pkr_report.csv` and share it via WhatsApp, Email, or Google Drive.
- **Dark Mode:** Switch between Light and Dark themes (saved automatically).
- **Log Out:** Signs out of your current account safely without deleting your saved records.

![Reports & Settings](screenshots/07_reports.png)

---

## Troubleshooting
- **Inflation card shows `(cached)`:** You're offline or the World Bank server didn't respond. Connect to the internet and tap the refresh icon.
- **Notifications don't appear:** Make sure notification permission is enabled for **Budget Planner** in your phone's App Settings (especially on Android 13+).
- **Camera doesn't open:** Allow Camera permission in App Settings, or use **Gallery** instead.

