import 'package:flutter_test/flutter_test.dart';

import 'package:budget_planner/core/formatters.dart';
import 'package:budget_planner/models/budget_model.dart';
import 'package:budget_planner/models/transaction_model.dart';
import 'package:budget_planner/services/auth_service.dart';
import 'package:budget_planner/services/export_service.dart';

void main() {
  group('AppFormatters', () {
    test('formats PKR amounts with comma separators', () {
      expect(AppFormatters.formatPkr(0), 'Rs. 0');
      expect(AppFormatters.formatPkr(12500), 'Rs. 12,500');
      expect(AppFormatters.formatPkr(-450.5), '-Rs. 450.5');
    });

    test('formats ISO dates and month keys', () {
      final date = DateTime(2026, 12, 21);
      expect(AppFormatters.toIsoDate(date), '2026-12-21');
      expect(AppFormatters.toMonthKey(date), '2026-12');
    });
  });

  group('AuthService', () {
    test('hashes passwords consistently and uses email as salt', () {
      final auth = AuthService();
      final hashA = auth.hashPassword('alice@test.com', 'secret123');
      final hashARepeat = auth.hashPassword('ALICE@test.com ', 'secret123');
      final hashB = auth.hashPassword('bob@test.com', 'secret123');

      expect(hashA, equals(hashARepeat));
      expect(hashA, isNot(equals(hashB)));
      expect(hashA, isNot(equals('secret123')));
    });
  });

  group('Models & Export', () {
    test('TransactionModel and BudgetModel round-trip through maps', () {
      const tx = TransactionModel(
        id: 1,
        userId: 7,
        title: 'Lunch',
        amount: 650,
        type: 'expense',
        category: 'Food & Dining',
        date: '2026-12-21',
        note: 'Cafeteria',
      );
      final rebuiltTx = TransactionModel.fromMap(tx.toMap());
      expect(rebuiltTx.title, 'Lunch');
      expect(rebuiltTx.amount, 650);
      expect(rebuiltTx.isIncome, false);

      const budget = BudgetModel(
        id: 2,
        userId: 7,
        category: 'Overall',
        monthlyLimit: 30000,
        monthYear: '2026-12',
      );
      final rebuiltBudget = BudgetModel.fromMap(budget.toMap());
      expect(rebuiltBudget.category, 'Overall');
      expect(rebuiltBudget.monthlyLimit, 30000);
    });

    test('ExportService builds valid CSV header and transaction row', () {
      const tx = TransactionModel(
        userId: 1,
        title: 'Bus Pass',
        amount: 1200,
        type: 'expense',
        category: 'Transport',
        date: '2026-12-21',
      );
      final csvText = ExportService.buildCsv([tx]);
      expect(csvText, contains('Date,Title,Type,Category,Amount (PKR),Note'));
      expect(csvText, contains('2026-12-21,Bus Pass,expense,Transport,1200.00'));
    });
  });
}
