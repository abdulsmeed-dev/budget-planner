import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';

/// Manages PKR transactions, monthly budgets, totals, alerts,
/// and UI filter/form state using Provider (no setState).
class BudgetProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  int? _userId;
  bool _isLoading = false;
  List<TransactionModel> _transactions = [];
  List<BudgetModel> _budgets = [];
  String _selectedMonth = AppFormatters.toMonthKey(DateTime.now());

  // History screen filter state.
  String _searchQuery = '';
  String _typeFilter = 'all'; // 'all' | 'income' | 'expense'

  // Budget dialog state.
  String _budgetDialogCategory = 'Overall';

  // Add/Edit Transaction form state.
  String _formType = 'expense';
  String _formCategory = AppConstants.expenseCategories.first;
  DateTime _formDate = DateTime.now();
  String? _formReceiptPath;
  bool _isSavingForm = false;

  bool get isLoading => _isLoading;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<BudgetModel> get budgets => List.unmodifiable(_budgets);
  String get selectedMonth => _selectedMonth;

  String get searchQuery => _searchQuery;
  String get typeFilter => _typeFilter;
  String get budgetDialogCategory => _budgetDialogCategory;

  String get formType => _formType;
  String get formCategory => _formCategory;
  DateTime get formDate => _formDate;
  String? get formReceiptPath => _formReceiptPath;
  bool get isSavingForm => _isSavingForm;

  List<String> get formCategories => _formType == 'income'
      ? AppConstants.incomeCategories
      : AppConstants.expenseCategories;

  // -------------------- FILTER & FORM SETTERS --------------------

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void setTypeFilter(String filter) {
    _typeFilter = filter;
    notifyListeners();
  }

  List<TransactionModel> get filteredTransactions {
    return _transactions.where((tx) {
      if (_typeFilter != 'all' && tx.type != _typeFilter) return false;
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return tx.title.toLowerCase().contains(q) ||
          tx.category.toLowerCase().contains(q);
    }).toList();
  }

  void setBudgetDialogCategory(String category) {
    _budgetDialogCategory = category;
    notifyListeners();
  }

  void initTransactionForm(TransactionModel? existing) {
    if (existing != null) {
      _formType = existing.type;
      _formCategory = existing.category;
      _formDate = DateTime.tryParse(existing.date) ?? DateTime.now();
      _formReceiptPath = existing.receiptPath;
    } else {
      _formType = 'expense';
      _formCategory = AppConstants.expenseCategories.first;
      _formDate = DateTime.now();
      _formReceiptPath = null;
    }
    _isSavingForm = false;
    notifyListeners();
  }

  void setFormType(String type) {
    _formType = type;
    _formCategory = formCategories.first;
    notifyListeners();
  }

  void setFormCategory(String category) {
    _formCategory = category;
    notifyListeners();
  }

  void setFormDate(DateTime date) {
    _formDate = date;
    notifyListeners();
  }

  void setFormReceiptPath(String? path) {
    _formReceiptPath = path;
    notifyListeners();
  }

  // -------------------- DATA LOADING --------------------

  /// Loads transactions and current-month budgets for the logged-in user.
  Future<void> loadForUser(int? userId) async {
    _userId = userId;
    _searchQuery = '';
    _typeFilter = 'all';
    if (userId == null) {
      _transactions = [];
      _budgets = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _transactions = await _db.getTransactions(userId);
    _budgets = await _db.getBudgetsForMonth(userId, _selectedMonth);
    _isLoading = false;
    notifyListeners();
  }

  /// Switches the active month (`YYYY-MM`) and reloads budgets for it.
  Future<void> changeMonth(String monthYear) async {
    _selectedMonth = monthYear;
    if (_userId != null) {
      _budgets = await _db.getBudgetsForMonth(_userId!, _selectedMonth);
    }
    notifyListeners();
  }

  // -------------------- CALCULATIONS --------------------

  /// All transactions belonging to the selected month.
  List<TransactionModel> get monthTransactions =>
      _transactions.where((tx) => tx.date.startsWith(_selectedMonth)).toList();

  double get totalIncome => _transactions
      .where((tx) => tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get totalExpense => _transactions
      .where((tx) => !tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get currentBalance => totalIncome - totalExpense;

  double get monthIncome => monthTransactions
      .where((tx) => tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get monthExpense => monthTransactions
      .where((tx) => !tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Returns total PKR spent in a given category during the selected month.
  double spentInCategory(String category) {
    if (category == 'Overall') return monthExpense;
    return monthTransactions
        .where((tx) => !tx.isIncome && tx.category == category)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  /// Overall monthly budget model, if set.
  BudgetModel? get overallBudget {
    for (final b in _budgets) {
      if (b.category == 'Overall') return b;
    }
    return null;
  }

  /// Simple Safe-to-Spend Today estimate based on Overall monthly budget.
  double? get safeToSpendToday {
    final overall = overallBudget;
    if (overall == null) return null;
    final remaining = overall.monthlyLimit - monthExpense;
    if (remaining <= 0) return 0;

    final now = DateTime.now();
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    final daysLeft = (lastDay - now.day + 1).clamp(1, 31);
    return remaining / daysLeft;
  }

  /// Map of expense category -> total PKR spent in the selected month (for pie chart).
  Map<String, double> get expenseByCategory {
    final map = <String, double>{};
    for (final tx in monthTransactions) {
      if (tx.isIncome) continue;
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    return map;
  }

  // -------------------- TRANSACTION CRUD --------------------

  Future<void> addTransaction(TransactionModel tx) async {
    if (_userId == null) return;
    _isSavingForm = true;
    notifyListeners();

    final beforeOverall = spentInCategory('Overall');
    final beforeCategory = spentInCategory(tx.category);

    await _db.insertTransaction(tx);
    _transactions = await _db.getTransactions(_userId!);
    _isSavingForm = false;
    notifyListeners();

    if (!tx.isIncome && tx.date.startsWith(_selectedMonth)) {
      await _checkBudgetAlerts(
        category: tx.category,
        beforeCategory: beforeCategory,
        beforeOverall: beforeOverall,
      );
    }
  }

  Future<void> updateTransaction(TransactionModel tx) async {
    if (_userId == null) return;
    _isSavingForm = true;
    notifyListeners();

    final beforeOverall = spentInCategory('Overall');
    final beforeCategory = spentInCategory(tx.category);

    await _db.updateTransaction(tx);
    _transactions = await _db.getTransactions(_userId!);
    _isSavingForm = false;
    notifyListeners();

    if (!tx.isIncome && tx.date.startsWith(_selectedMonth)) {
      await _checkBudgetAlerts(
        category: tx.category,
        beforeCategory: beforeCategory,
        beforeOverall: beforeOverall,
      );
    }
  }

  Future<void> deleteTransaction(int id) async {
    if (_userId == null) return;
    await _db.deleteTransaction(id, _userId!);
    _transactions = await _db.getTransactions(_userId!);
    notifyListeners();
  }

  // -------------------- BUDGET CRUD --------------------

  Future<void> saveBudget({
    required String category,
    required double monthlyLimit,
  }) async {
    if (_userId == null) return;
    final budget = BudgetModel(
      userId: _userId!,
      category: category,
      monthlyLimit: monthlyLimit,
      monthYear: _selectedMonth,
    );
    await _db.upsertBudget(budget);
    _budgets = await _db.getBudgetsForMonth(_userId!, _selectedMonth);
    notifyListeners();
  }

  Future<void> deleteBudget(int id) async {
    if (_userId == null) return;
    await _db.deleteBudget(id, _userId!);
    _budgets = await _db.getBudgetsForMonth(_userId!, _selectedMonth);
    notifyListeners();
  }

  // -------------------- ALERT CHECK --------------------

  /// Fires a local notification when spending crosses 80% or 100% of a limit.
  Future<void> _checkBudgetAlerts({
    required String category,
    required double beforeCategory,
    required double beforeOverall,
  }) async {
    for (final budget in _budgets) {
      if (budget.monthlyLimit <= 0) continue;

      final isOverall = budget.category == 'Overall';
      if (!isOverall && budget.category != category) continue;

      final before = isOverall ? beforeOverall : beforeCategory;
      final after = spentInCategory(budget.category);
      final beforePct = before / budget.monthlyLimit;
      final afterPct = after / budget.monthlyLimit;

      if (beforePct < 1.0 && afterPct >= 1.0) {
        await NotificationService.instance.showBudgetAlert(
          id: budget.hashCode,
          title: 'Budget Exceeded: ${budget.category}',
          body:
              'Spent ${AppFormatters.formatPkr(after)} of ${AppFormatters.formatPkr(budget.monthlyLimit)}.',
        );
      } else if (beforePct < 0.8 && afterPct >= 0.8) {
        await NotificationService.instance.showBudgetAlert(
          id: budget.hashCode + 1,
          title: 'Budget Warning (80%): ${budget.category}',
          body:
              'Spent ${AppFormatters.formatPkr(after)} of ${AppFormatters.formatPkr(budget.monthlyLimit)}.',
        );
      }
    }
  }
}
