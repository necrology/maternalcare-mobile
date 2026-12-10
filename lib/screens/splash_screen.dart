import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/services/local_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await LocalStorage.init();
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final loggedIn = await LocalStorage.isLoggedIn();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      loggedIn ? RouteConstants.home : RouteConstants.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.favorite_rounded, size: 44, color: Colors.white),
            ),
            const SizedBox(height: 18),
            const Text(
              'MaternalCare',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: .3),
            ),
            const SizedBox(height: 6),
            Text(
              'Monitoring TTV Ibu Hamil',
              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .8)),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white.withValues(alpha: .8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
