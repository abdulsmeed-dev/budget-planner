import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../budgets/budgets_screen.dart';
import '../reports/reports_screen.dart';
import '../transactions/transactions_screen.dart';
import 'home_screen.dart';

/// Main bottom-navigation shell using AppProvider (no setState).
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    const screens = [
      HomeScreen(),
      TransactionsScreen(),
      BudgetsScreen(),
      ReportsScreen(),
    ];

    return Scaffold(
      body: screens[app.selectedTabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.selectedTabIndex,
        onDestinationSelected: (index) =>
            context.read<AppProvider>().setTabIndex(index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings_rounded),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
