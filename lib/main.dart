import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/analytics_service.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/preferences_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Pass all uncaught errors from the framework to Crashlytics.
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    final analyticsService = AnalyticsService();
    final authService = AuthService(analyticsService);

    runApp(
      MultiProvider(
        providers: [
          Provider<AnalyticsService>.value(value: analyticsService),
          Provider<AuthService>.value(value: authService),
          Provider<FirestoreService>(
            create: (_) => FirestoreService(),
          ),
          ChangeNotifierProvider<PreferencesService>(
            create: (_) => PreferencesService(analyticsService),
          ),
        ],
        child: const MyApp(),
      ),
    );
  }, (error, stack) =>
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch preferences to rebuild MaterialApp when theme changes
    final prefs = context.watch<PreferencesService>();
    
    return MaterialApp(
      title: 'Anti-A',
      debugShowCheckedModeBanner: false,
      navigatorObservers: <NavigatorObserver>[
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
      // Use dynamic theme based on preference
      theme: prefs.isMidnightTheme ? AppTheme.midnightTheme : AppTheme.standardTheme,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    
    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final User? user = snapshot.data;
          if (user == null) {
             return const LoginScreen();
          }
          return const HomeScreen();
        }
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFF00FF94)),
          ),
        );
      },
    );
  }
}
