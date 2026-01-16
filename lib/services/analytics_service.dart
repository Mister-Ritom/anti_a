import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  FirebaseAnalytics get analytics => _analytics;

  Future<void> logLogin(String method) async {
    try {
      await _analytics.logLogin(loginMethod: method);
    } catch (e) {
      debugPrint('Analytics Error: $e');
    }
  }

  Future<void> logImpulse({required double amount, required String category}) async {
    try {
      await _analytics.logEvent(
        name: 'log_impulse',
        parameters: {
          'amount': amount,
          'category': category,
        },
      );
    } catch (e) {
      debugPrint('Analytics Error: $e');
    }
  }

  Future<void> logExpense({required double amount, required String category}) async {
     try {
      await _analytics.logEvent(
        name: 'log_expense',
        parameters: {
          'amount': amount,
          'category': category,
        },
      );
    } catch (e) {
      debugPrint('Analytics Error: $e');
    }
  }
  
  Future<void> logGoalSet(double targetAmount) async {
    try {
       await _analytics.logEvent(
         name: 'set_goal',
         parameters: {
           'target_amount': targetAmount,
         },
       );
    } catch (e) {
       debugPrint('Analytics Error: $e');
    }
  }

  Future<void> setAnalyticsCollectionEnabled(bool enabled) async {
    try {
      await _analytics.setAnalyticsCollectionEnabled(enabled);
      debugPrint('Analytics Collection Enabled: $enabled');
    } catch (e) {
      debugPrint('Analytics Error: $e');
    }
  }

  Future<void> logEvent({required String name, Map<String, Object>? parameters}) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (e) {
      debugPrint('Analytics Error: $e');
    }
  }
}
