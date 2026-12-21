import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../providers/app_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../services/export_service.dart';

/// Simple Reports & Settings tab using Provider (no setState).
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const List<Color> _chartColors = [
    Color(0xFF0D9488),
    Color(0xFF2563EB),
    Color(0xFFD97706),
    Color(0xFFDC2626),
    Color(0xFF7C3AED),
    Color(0xFF16A34A),
    Color(0xFFDB2777),
    Color(0xFF4F46E5),
    Color(0xFF64748B),
  ];

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Log Out',
              style: TextStyle(color: AppTheme.expenseColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    final transactions = context.read<BudgetProvider>().transactions;
    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transactions to export yet.')),
      );
      return;
    }

    try {
      await ExportService.shareTransactionsCsv(transactions);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final provider = context.watch<BudgetProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final categoryTotals = provider.expenseByCategory;
    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalMonthExpense = provider.monthExpense;

    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spending Breakdown (${provider.selectedMonth})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (entries.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'Add some expenses to see your chart.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else ...[
                      SizedBox(
                        height: 176,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 42,
                            sections: List.generate(entries.length, (i) {
                              final item = entries[i];
                              final pct = totalMonthExpense == 0
                                  ? 0
                                  : (item.value / totalMonthExpense * 100);
                              return PieChartSectionData(
                                color: _chartColors[i % _chartColors.length],
                                value: item.value,
                                radius: 55,
                                title: '${pct.toStringAsFixed(0)}%',
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...List.generate(entries.length, (i) {
                        final item = entries[i];
                        final color = _chartColors[i % _chartColors.length];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item.key)),
                              Text(
                                AppFormatters.formatPkr(item.value),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(user?.name ?? 'User'),
                    subtitle: Text(user?.email ?? ''),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.file_download_outlined),
                    title: const Text('Export Transactions (CSV)'),
                    subtitle: const Text('Share your PKR expense report'),
                    trailing: const Icon(Icons.share_outlined),
                    onTap: () => _exportCsv(context),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: Icon(
                      app.isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                    title: const Text('Dark Mode'),
                    value: app.isDarkMode,
                    onChanged: (_) =>
                        context.read<AppProvider>().toggleTheme(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppTheme.expenseColor,
                    ),
                    title: const Text(
                      'Log Out',
                      style: TextStyle(color: AppTheme.expenseColor),
                    ),
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
