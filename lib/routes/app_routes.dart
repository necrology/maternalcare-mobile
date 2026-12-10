import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/dashboard/dashboard_screen.dart' show DashboardScreen;
import '../screens/pasien/pasien_list_screen.dart';
import '../screens/pasien/pasien_detail_screen.dart';
import '../screens/pasien/tambah_pasien_screen.dart';
import '../screens/monitoring/monitoring_screen.dart';
import '../screens/monitoring/tambah_monitoring_screen.dart';
import '../screens/profile/profile_screen.dart' show ProfileScreen;

class RouteConstants {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String pasienList = '/pasien';
  static const String pasienDetail = '/pasien/detail';
  static const String tambahPasien = '/pasien/tambah';
  static const String editPasien = '/pasien/edit';
  static const String monitoringList = '/monitoring';
  static const String tambahMonitoring = '/monitoring/tambah';
  static const String profile = '/profile';
  static const String notFound = '/404';

  /// All named route mappings
  static Map<String, MaterialPageRoute Function(RouteSettings)> routes = {
    splash: (_) => MaterialPageRoute(builder: (_) => const SplashScreen()),
    login: (_) => MaterialPageRoute(builder: (_) => const LoginScreen()),
    register: (_) => MaterialPageRoute(builder: (_) => const RegisterScreen()),
    home: (_) => MaterialPageRoute(builder: (_) => const HomeScreen()),
    dashboard: (_) => MaterialPageRoute(builder: (_) => const DashboardScreen()),
    pasienList: (_) => MaterialPageRoute(builder: (_) => const PasienListScreen()),
    pasienDetail: (settings) => MaterialPageRoute(
          builder: (_) => const PasienDetailScreen(),
          settings: settings,
        ),
    tambahPasien: (settings) => MaterialPageRoute(
          builder: (_) => const TambahPasienScreen(),
          settings: settings,
        ),
    monitoringList: (_) => MaterialPageRoute(builder: (_) => const MonitoringScreen()),
    tambahMonitoring: (settings) => MaterialPageRoute(
          builder: (_) => const TambahMonitoringScreen(),
          settings: settings,
        ),
    profile: (_) => MaterialPageRoute(builder: (_) => const ProfileScreen()),
  };

  /// Handles system back from the shell: returns to Beranda before exiting.
  static void tapFeedback() => HapticFeedback.selectionClick();
}
