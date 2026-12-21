/// Application-wide constants for Budget Planner (PKR only).
class AppConstants {
  AppConstants._();

  static const String appName = 'Budget Planner';
  static const String currencyCode = 'PKR';
  static const String currencySymbol = 'Rs.';

  /// Free, no-key World Bank API endpoint for Pakistan annual inflation (CPI %).
  /// Satisfies the external API requirement while keeping the app 100% PKR-only.
  static const String pakistanInflationApiUrl =
      'https://api.worldbank.org/v2/country/PK/indicator/FP.CPI.TOTL.ZG?format=json&per_page=6';

  /// Default expense categories.
  static const List<String> expenseCategories = [
    'Food & Dining',
    'Transport',
    'Bills & Utilities',
    'Education',
    'Shopping',
    'Health',
    'Entertainment',
    'Groceries',
    'Other',
  ];

  /// Default income categories.
  static const List<String> incomeCategories = [
    'Allowance',
    'Salary',
    'Freelance',
    'Scholarship',
    'Gift',
    'Other',
  ];
}
