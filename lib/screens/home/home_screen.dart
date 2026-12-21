import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../services/inflation_service.dart';
import '../../widgets/inflation_card.dart';
import '../../widgets/transaction_tile.dart';
import '../transactions/add_transaction_screen.dart';

/// Home dashboard tab showing live PKR balance, budget progress,
/// the simple World Bank inflation card, and recent transactions.
class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final InflationService _inflationService = InflationService();
  InflationInfo? _inflationInfo;
  bool _loadingInflation = true;

  @override
  void initState() {
    super.initState();
    _loadInflation();
  }

  Future<void> _loadInflation() async {
    setState(() => _loadingInflation = true);
    final info = await _inflationService.fetchLatestInflation();
    if (!mounted) return;
    setState(() {
      _inflationInfo = info;
      _loadingInflation = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final budgetProvider = context.watch<BudgetProvider>();
    final textTheme = Theme.of(context).textTheme;
    final recent = budgetProvider.transactions.take(5).toList();
    final overall = budgetProvider.overallBudget;

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${user?.name ?? 'User'}'),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Light mode' : 'Dark mode',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Transaction',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadInflation,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              // PKR Balance Summary Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Balance (PKR)',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormatters.formatPkr(budgetProvider.currentBalance),
                      style: textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryMiniTile(
                            label: 'Income',
                            amount: AppFormatters.formatPkr(
                              budgetProvider.totalIncome,
                            ),
                            icon: Icons.arrow_downward_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryMiniTile(
                            label: 'Expense',
                            amount: AppFormatters.formatPkr(
                              budgetProvider.totalExpense,
                            ),
                            icon: Icons.arrow_upward_rounded,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (overall != null) ...[
                const SizedBox(height: 12),
                _MonthlyBudgetMiniCard(
                  spent: budgetProvider.monthExpense,
                  limit: overall.monthlyLimit,
                ),
              ],
              const SizedBox(height: 12),
              // Simple World Bank API Card (External API requirement)
              InflationCard(
                info: _inflationInfo,
                isLoading: _loadingInflation,
                onRefresh: _loadInflation,
              ),
              const SizedBox(height: 16),
              Text(
                'Recent Transactions',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (recent.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 40,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No transactions yet.',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap the + button to add your first PKR income or expense.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...recent.map(
                  (tx) => TransactionTile(
                    transaction: tx,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTransactionScreen(existing: tx),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyBudgetMiniCard extends StatelessWidget {
  final double spent;
  final double limit;

  const _MonthlyBudgetMiniCard({required this.spent, required this.limit});

  @override
  Widget build(BuildContext context) {
    final ratio = limit <= 0 ? 0.0 : spent / limit;
    final color = ratio >= 1.0
        ? AppTheme.expenseColor
        : ratio >= 0.8
        ? AppTheme.warningColor
        : AppTheme.incomeColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Monthly Budget',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${(ratio * 100).round()}%',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 6),
            Text(
              '${AppFormatters.formatPkr(spent)} of ${AppFormatters.formatPkr(limit)}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMiniTile extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;

  const _SummaryMiniTile({
    required this.label,
    required this.amount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  amount,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
