/// Application-wide constants for Budget Planner.
class AppConstants {
  AppConstants._();

  static const String appName = 'Budget Planner';
  static const String defaultCurrency = 'PKR';

  /// Free, no-key currency exchange rate endpoint with full PKR support.
  static String exchangeRateUrl(String baseCurrency) =>
      'https://open.er-api.com/v6/latest/$baseCurrency';

  /// Commonly used currencies shown first in selectors.
  static const List<String> featuredCurrencies = [
    'PKR',
    'USD',
    'EUR',
    'GBP',
    'AED',
    'SAR',
    'CAD',
    'AUD',
    'INR',
  ];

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

