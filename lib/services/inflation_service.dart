import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';

/// Holds Pakistan's latest annual inflation rate fetched from the World Bank API.
class InflationInfo {
  final String year;
  final double ratePercent;
  final bool isFromCache;

  const InflationInfo({
    required this.year,
    required this.ratePercent,
    this.isFromCache = false,
  });
}

/// Simple external API service: one GET call to World Bank Pakistan CPI data.
/// Caches the last value in SharedPreferences so it still works offline.
class InflationService {
  static const String _yearKey = 'wb_inflation_year';
  static const String _rateKey = 'wb_inflation_rate';

  Future<InflationInfo?> fetchLatestInflation() async {
    try {
      final response = await http
          .get(Uri.parse(AppConstants.pakistanInflationApiUrl))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        // World Bank JSON response is a 2-element list: [metadata, dataList].
        final decoded = jsonDecode(response.body) as List<dynamic>;
        if (decoded.length > 1 && decoded[1] is List) {
          final records = decoded[1] as List<dynamic>;
          for (final item in records) {
            final map = item as Map<String, dynamic>;
            final value = map['value'];
            final year = map['date']?.toString();
            if (value != null && year != null) {
              final rate = (value as num).toDouble();
              await _saveCache(year, rate);
              return InflationInfo(year: year, ratePercent: rate);
            }
          }
        }
      }
    } catch (_) {
      // If offline or request fails, fall back to cached value below.
    }

    return _loadCache();
  }

  Future<void> _saveCache(String year, double rate) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_yearKey, year);
    await prefs.setDouble(_rateKey, rate);
  }

  Future<InflationInfo?> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final year = prefs.getString(_yearKey);
    final rate = prefs.getDouble(_rateKey);
    if (year == null || rate == null) return null;
    return InflationInfo(year: year, ratePercent: rate, isFromCache: true);
  }
}

