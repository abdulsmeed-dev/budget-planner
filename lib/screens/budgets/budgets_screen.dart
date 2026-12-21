import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/budget_model.dart';
import '../../providers/budget_provider.dart';

/// Monthly PKR budgets screen using BudgetProvider for all state (no setState).
class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  Future<void> _showBudgetDialog(
    BuildContext context, {
    String? initialCategory,
    double? initialLimit,
  }) async {
    final options = ['Overall', ...AppConstants.expenseCategories];
    context
        .read<BudgetProvider>()
        .setBudgetDialogCategory(initialCategory ?? options.first);

    final limitController = TextEditingController(
      text: initialLimit == null
          ? ''
          : AppFormatters.formatEditableAmount(initialLimit),
    );
    final formKey = GlobalKey<FormState>();

    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => Consumer<BudgetProvider>(
          builder: (context, budgetProvider, _) => AlertDialog(
            title: const Text('Set Monthly Budget'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: budgetProvider.budgetDialogCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: options
                        .map(
                          (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        context
                            .read<BudgetProvider>()
                            .setBudgetDialogCategory(value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: limitController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Monthly Limit (PKR)',
                      prefixText: 'Rs. ',
                    ),
                    validator: (value) {
                      final parsed = double.tryParse(value?.trim() ?? '');
                      if (parsed == null || !parsed.isFinite || parsed <= 0) {
                        return 'Enter a valid amount';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(90, 40),
                ),
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final limit = double.parse(limitController.text.trim());
                  await context.read<BudgetProvider>().saveBudget(
                        category: budgetProvider.budgetDialogCategory,
                        monthlyLimit: limit,
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );
    } finally {
      limitController.dispose();
    }
  }

  Future<void> _confirmDeleteBudget(
    BuildContext context,
    BudgetModel budget,
  ) async {
    final id = budget.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Budget'),
        content: Text('Delete monthly limit for "${budget.category}"?'),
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
    if (confirmed == true && context.mounted) {
      await context.read<BudgetProvider>().deleteBudget(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();
    final budgets = provider.budgets;
    final safeDaily = provider.safeToSpendToday;

    return Scaffold(
      appBar: AppBar(title: Text('Budgets (${provider.selectedMonth})')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBudgetDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Set Limit'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          children: [
            if (safeDaily != null)
              Card(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: ListTile(
                  leading: const Icon(
                    Icons.shield_outlined,
                    color: AppTheme.primaryColor,
                  ),
                  title: const Text(
                    'Safe to Spend Today',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Based on your Overall monthly budget'),
                  trailing: Text(
                    AppFormatters.formatPkr(safeDaily),
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (budgets.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.savings_outlined,
                        size: 48,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'No budgets set yet.',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap "Set Limit" to add an Overall or category budget and get 80% / 100% alerts.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...budgets.map(
                (budget) => _BudgetCard(
                  budget: budget,
                  spent: provider.spentInCategory(budget.category),
                  onEdit: () => _showBudgetDialog(
                    context,
                    initialCategory: budget.category,
                    initialLimit: budget.monthlyLimit,
                  ),
                  onDelete: () => _confirmDeleteBudget(context, budget),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final BudgetModel budget;
  final double spent;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetCard({
    required this.budget,
    required this.spent,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ratio =
        budget.monthlyLimit <= 0 ? 0.0 : (spent / budget.monthlyLimit);
    final pct = (ratio * 100).round();
    final progressColor = ratio >= 1.0
        ? AppTheme.expenseColor
        : ratio >= 0.8
            ? AppTheme.warningColor
            : AppTheme.incomeColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    budget.category,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  '$pct%',
                  style: TextStyle(
                    color: progressColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: progressColor,
              backgroundColor: progressColor.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 8),
            Text(
              '${AppFormatters.formatPkr(spent)} spent of ${AppFormatters.formatPkr(budget.monthlyLimit)}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
