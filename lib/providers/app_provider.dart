import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/inflation_service.dart';

/// Holds app-wide UI state (theme, splash timer, bottom tab, and World Bank card)
/// so screens never need `setState`.
class AppProvider extends ChangeNotifier {
  static const String _themeKey = 'is_dark_mode';

  final InflationService _inflationService = InflationService();

  bool _isDarkMode = false;
  bool _showSplash = true;
  int _selectedTabIndex = 0;

  InflationInfo? _inflationInfo;
  bool _loadingInflation = true;
  Timer? _splashTimer;

  bool get isDarkMode => _isDarkMode;
  bool get showSplash => _showSplash;
  int get selectedTabIndex => _selectedTabIndex;
  InflationInfo? get inflationInfo => _inflationInfo;
  bool get loadingInflation => _loadingInflation;

  /// Loads saved theme, starts the 1.5s splash timer, and fetches inflation data.
  Future<void> init() async {
    _splashTimer?.cancel();
    _splashTimer = Timer(const Duration(milliseconds: 1500), () {
      _showSplash = false;
      notifyListeners();
    });

    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    notifyListeners();

    await loadInflation();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
  }

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> loadInflation() async {
    _loadingInflation = true;
    notifyListeners();

    _inflationInfo = await _inflationService.fetchLatestInflation();
    _loadingInflation = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }
}

