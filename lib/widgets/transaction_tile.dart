import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/transaction_model.dart';

/// Reusable row widget for displaying one PKR transaction.
class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  static IconData iconForCategory(String category) {
    switch (category) {
      case 'Food & Dining':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_bus_rounded;
      case 'Bills & Utilities':
        return Icons.receipt_rounded;
      case 'Education':
        return Icons.school_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Health':
        return Icons.local_hospital_rounded;
      case 'Entertainment':
        return Icons.movie_outlined;
      case 'Groceries':
        return Icons.local_grocery_store_rounded;
      case 'Allowance':
      case 'Salary':
      case 'Freelance':
      case 'Scholarship':
      case 'Gift':
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final color = isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;
    final sign = isIncome ? '+' : '-';
    final hasReceipt =
        transaction.receiptPath != null && transaction.receiptPath!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(iconForCategory(transaction.category), color: color),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                transaction.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (hasReceipt) ...[
              const SizedBox(width: 4),
              const Icon(Icons.photo_outlined, size: 16, color: Colors.grey),
            ],
          ],
        ),
        subtitle: Text(
          '${transaction.category} • ${AppFormatters.toReadableDate(transaction.date)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '$sign${AppFormatters.formatPkr(transaction.amount)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

