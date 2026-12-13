import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/routes/navigator_key.dart';
import 'package:maternalcare/services/local_storage.dart';
import 'package:maternalcare/services/notification_service.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar: dark icons on a light surface.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));

  await LocalStorage.init();
  // Re-arm daily reminders. A reboot or an app update can drop pending alarms,
  // and the settings screen only schedules on toggle.
  unawaited(NotificationService().restoreSchedules());
  runApp(const MaternalCareApp());
}

class MaternalCareApp extends StatelessWidget {
  const MaternalCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
      ],
      child: MaterialApp(
        title: 'MaternalCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        initialRoute: RouteConstants.splash,
        navigatorKey: AppNavigator.key,
        onGenerateRoute: (settings) {
          final builder = RouteConstants.routes[settings.name];
          if (builder == null) {
            return MaterialPageRoute(
              builder: (_) => const _NotFoundScreen(),
              settings: settings,
            );
          }
          return builder(settings);
        },
        builder: (context, child) {
          // Constrain text scaling to keep layouts tidy at large font settings.
          final scale = MediaQuery.textScalerOf(context).clamp(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.2,
          );
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: scale),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppTheme.mutedLight),
            const SizedBox(height: 12),
            const Text('Halaman tidak ditemukan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              onPressed: () => Navigator.of(context)
                  .pushNamedAndRemoveUntil(RouteConstants.login, (_) => false),
              child: const Text('Kembali ke Login'),
            ),
          ],
        ),
      ),
    );
  }
}
