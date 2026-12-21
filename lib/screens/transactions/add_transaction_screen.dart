import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../services/receipt_service.dart';

/// Form screen to add or edit a PKR transaction using BudgetProvider (no setState).
/// Includes optional Camera / Gallery receipt photo attachment.
class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? existing;

  const AddTransactionScreen({super.key, this.existing});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final tx = widget.existing;
    if (tx != null) {
      _titleController.text = tx.title;
      _amountController.text = AppFormatters.formatEditableAmount(tx.amount);
      _noteController.text = tx.note ?? '';
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BudgetProvider>().initTransactionForm(widget.existing);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final provider = context.read<BudgetProvider>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = provider.formDate.isAfter(today)
        ? today
        : provider.formDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked != null && mounted) {
      context.read<BudgetProvider>().setFormDate(picked);
    }
  }

  Future<void> _attachReceipt({required bool fromCamera}) async {
    try {
      final path = await ReceiptService.instance.pickReceipt(
        fromCamera: fromCamera,
      );
      if (path != null && mounted) {
        context.read<BudgetProvider>().setFormReceiptPath(path);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick receipt image: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;

    final provider = context.read<BudgetProvider>();
    final amount = double.parse(_amountController.text.trim());
    final tx = TransactionModel(
      id: widget.existing?.id,
      userId: userId,
      title: _titleController.text.trim(),
      amount: amount,
      type: provider.formType,
      category: provider.formCategory,
      date: AppFormatters.toIsoDate(provider.formDate),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      receiptPath: provider.formReceiptPath,
    );

    if (_isEditing) {
      await provider.updateTransaction(tx);
    } else {
      await provider.addTransaction(tx);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final id = widget.existing?.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction?',
        ),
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
    if (confirmed != true || !mounted) return;
    await context.read<BudgetProvider>().deleteTransaction(id);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final categories = provider.formCategories;
    final receiptPath = provider.formReceiptPath;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(
                Icons.delete_outline,
                color: AppTheme.expenseColor,
              ),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Income / Expense selector
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'expense',
                      label: Text('Expense'),
                      icon: Icon(Icons.arrow_upward_rounded),
                    ),
                    ButtonSegment(
                      value: 'income',
                      label: Text('Income'),
                      icon: Icon(Icons.arrow_downward_rounded),
                    ),
                  ],
                  selected: {provider.formType},
                  onSelectionChanged: (values) =>
                      context.read<BudgetProvider>().setFormType(values.first),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Lunch, Bus fare, Monthly Allowance',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount (PKR)',
                    prefixText: 'Rs. ',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value?.trim() ?? '');
                    if (parsed == null || !parsed.isFinite || parsed <= 0) {
                      return 'Enter a valid amount greater than 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: categories.contains(provider.formCategory)
                      ? provider.formCategory
                      : categories.first,
                  key: ValueKey(provider.formType),
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      context.read<BudgetProvider>().setFormCategory(value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Date'),
                    subtitle: Text(
                      AppFormatters.toReadableDate(
                        AppFormatters.toIsoDate(provider.formDate),
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                // Receipt Photo Attachment (Camera / Gallery mobile feature)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Receipt Photo (Optional)',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        if (receiptPath != null &&
                            File(receiptPath).existsSync()) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(receiptPath),
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.camera_alt_outlined),
                                label: const Text('Camera'),
                                onPressed: () =>
                                    _attachReceipt(fromCamera: true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.photo_library_outlined),
                                label: const Text('Gallery'),
                                onPressed: () =>
                                    _attachReceipt(fromCamera: false),
                              ),
                            ),
                            if (receiptPath != null) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'Remove photo',
                                icon: const Icon(
                                  Icons.close,
                                  color: AppTheme.expenseColor,
                                ),
                                onPressed: () => context
                                    .read<BudgetProvider>()
                                    .setFormReceiptPath(null),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: provider.isSavingForm ? null : _save,
                  child: Text(
                    _isEditing ? 'Update Transaction' : 'Save Transaction',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
