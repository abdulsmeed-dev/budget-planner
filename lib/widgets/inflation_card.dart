import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/inflation_service.dart';

/// Simple card that displays Pakistan's latest annual inflation rate
/// fetched from the World Bank API (external API requirement).
class InflationCard extends StatelessWidget {
  final InflationInfo? info;
  final bool isLoading;
  final VoidCallback onRefresh;

  const InflationCard({
    super.key,
    required this.info,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = isLoading
        ? 'Fetching latest data...'
        : info == null
            ? 'Tap refresh when online to load'
            : '${info!.year} annual CPI${info!.isFromCache ? ' (cached)' : ' • World Bank'}';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
          child: const Icon(
            Icons.trending_up_rounded,
            color: AppTheme.primaryColor,
          ),
        ),
        title: Text(
          info == null
              ? 'Pakistan Inflation'
              : 'Pakistan Inflation: ${info!.ratePercent.toStringAsFixed(2)}%',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: isLoading ? null : onRefresh,
        ),
      ),
    );
  }
}

