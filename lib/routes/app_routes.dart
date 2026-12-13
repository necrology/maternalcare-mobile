import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';

/// Named routes for the patient-only Android app.
///
/// Staff surfaces (patient lists, patient CRUD, clinical monitoring entry)
/// live exclusively on the web dashboard and are intentionally absent here.
/// "Data Diri" is a tab inside [HomeScreen], not a standalone route.
class RouteConstants {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String notFound = '/404';

  /// All named route mappings
  static Map<String, MaterialPageRoute Function(RouteSettings)> routes = {
    splash: (_) => MaterialPageRoute(builder: (_) => const SplashScreen()),
    login: (_) => MaterialPageRoute(builder: (_) => const LoginScreen()),
    register: (_) => MaterialPageRoute(builder: (_) => const RegisterScreen()),
    home: (_) => MaterialPageRoute(builder: (_) => const HomeScreen()),
  };

  /// Light haptic used by tabs and primary actions.
  static void tapFeedback() => HapticFeedback.selectionClick();
}
