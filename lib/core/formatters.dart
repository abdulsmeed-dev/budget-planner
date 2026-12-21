import 'package:intl/intl.dart';
import 'constants.dart';

/// Simple formatting helpers for PKR amounts and dates.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _numberFormat = NumberFormat('#,##0.##');

  /// Formats a numeric amount as PKR, e.g. `Rs. 12,500`.
  static String formatPkr(double amount) {
    final prefix = amount < 0 ? '-' : '';
    return '$prefix${AppConstants.currencySymbol} ${_numberFormat.format(amount.abs())}';
  }

  /// Returns `YYYY-MM-DD` for storing dates in SQLite.
  static String toIsoDate(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  /// Returns `YYYY-MM` for grouping monthly budgets and totals.
  static String toMonthKey(DateTime date) =>
      DateFormat('yyyy-MM').format(date);

  /// Returns a friendly date string, e.g. `21 Dec 2026`.
  static String toReadableDate(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    return DateFormat('dd MMM yyyy').format(parsed);
  }
}

