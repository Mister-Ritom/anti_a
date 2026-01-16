import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'analytics_service.dart';

class PreferencesService extends ChangeNotifier {
  String _currency = '\$';
  bool _isMidnightTheme = true;
  bool _analyticsEnabled = true;
  bool _isLoading = true;
  final AnalyticsService _analyticsService;

  String get currency => _currency;
  bool get isMidnightTheme => _isMidnightTheme;
  bool get analyticsEnabled => _analyticsEnabled;
  bool get isLoading => _isLoading;

  PreferencesService(this._analyticsService) {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _currency = prefs.getString('currency') ?? '\$';
    _isMidnightTheme = prefs.getBool('is_midnight_theme') ?? true;
    _analyticsEnabled = prefs.getBool('analytics_enabled') ?? true;
    
    // Set initial analytics state
    await _analyticsService.setAnalyticsCollectionEnabled(_analyticsEnabled);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setCurrency(String symbol) async {
    _currency = symbol;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', symbol);
  }

  Future<void> setMidnightTheme(bool isEnabled) async {
    _isMidnightTheme = isEnabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_midnight_theme', isEnabled);
  }
  
  Future<void> setAnalyticsEnabled(bool isEnabled) async {
    _analyticsEnabled = isEnabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('analytics_enabled', isEnabled);
    
    // Update live state
    await _analyticsService.setAnalyticsCollectionEnabled(isEnabled);
  }
}
