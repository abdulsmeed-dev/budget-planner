import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/transaction_model.dart';
import '../../providers/budget_provider.dart';
import '../../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

/// Read-only detail screen for a single PKR transaction.
/// Provides clear Edit, Delete (with confirmation), and Receipt zoom actions.
class TransactionDetailScreen extends StatelessWidget {
  final int transactionId;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
  });

  TransactionModel? _findTransaction(BudgetProvider provider) {
    for (final tx in provider.transactions) {
      if (tx.id == transactionId) return tx;
    }
    return null;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TransactionModel tx,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text('Are you sure you want to delete "${tx.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.expenseColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted || tx.id == null) return;
    await context.read<BudgetProvider>().deleteTransaction(tx.id!);
    if (!context.mounted) return;
    Navigator.pop(context);
  }

  void _openEdit(BuildContext context, TransactionModel tx) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTransactionScreen(existing: tx)),
    );
  }

  void _openReceiptPreview(BuildContext context, String path) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: Image.file(File(path), fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final tx = _findTransaction(provider);

    if (tx == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transaction Details')),
        body: const SafeArea(
          child: Center(
            child: Text(
              'Transaction not found.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    final isIncome = tx.isIncome;
    final color = isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;
    final sign = isIncome ? '+' : '-';
    final hasReceipt =
        tx.receiptPath != null && File(tx.receiptPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _openEdit(context, tx),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(
              Icons.delete_outline,
              color: AppTheme.expenseColor,
            ),
            onPressed: () => _confirmDelete(context, tx),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Amount & type header card
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(
                        TransactionTile.iconForCategory(tx.category),
                        size: 30,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      label: Text(
                        isIncome ? 'Income' : 'Expense',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: color.withValues(alpha: 0.1),
                      side: BorderSide.none,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$sign${AppFormatters.formatPkr(tx.amount)}',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tx.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Information card
            Card(
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.category_outlined,
                    label: 'Category',
                    value: tx.category,
                  ),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date',
                    value: AppFormatters.toReadableDate(tx.date),
                  ),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.swap_vert_rounded,
                    label: 'Type',
                    value: isIncome ? 'Income' : 'Expense',
                  ),
                  if (tx.note != null && tx.note!.isNotEmpty) ...[
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.notes_outlined,
                      label: 'Note',
                      value: tx.note!,
                    ),
                  ],
                ],
              ),
            ),
            if (hasReceipt) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.photo_outlined, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Receipt Photo',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Spacer(),
                          Text(
                            'Tap to view',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () =>
                            _openReceiptPreview(context, tx.receiptPath!),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(tx.receiptPath!),
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Transaction'),
              onPressed: () => _openEdit(context, tx),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.expenseColor,
                side: const BorderSide(color: AppTheme.expenseColor),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete Transaction'),
              onPressed: () => _confirmDelete(context, tx),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    );
  }
}

