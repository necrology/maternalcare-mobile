import 'dart:async';
import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_constants.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/services/local_storage.dart';
import 'package:provider/provider.dart';

/// Mixin for auth guards — checks if user is authenticated
mixin AuthGuard<T extends StatefulWidget> on State<T> {
  bool _isNavigated = false;

  Future<bool> checkAuth(BuildContext context) async {
    final isLoggedIn = await LocalStorage.isLoggedIn();
    if (!isLoggedIn) {
      if (!_isNavigated) {
        _isNavigated = true;
        if (context.mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppConstants.tokenKey, // This should be the login route key
            (route) => false,
          );
        }
      }
      return false;
    }
    return true;
  }
}
