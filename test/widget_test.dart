import 'package:flutter_test/flutter_test.dart';

import 'package:budget_planner/core/formatters.dart';
import 'package:budget_planner/services/auth_service.dart';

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
}
