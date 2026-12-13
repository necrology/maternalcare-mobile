import 'package:flutter/material.dart';

/// Global navigator handle.
///
/// The Dio interceptor lives outside the widget tree, so it needs a way to
/// send the user back to the login screen when the API rejects a stored token
/// (expired, or the account was deleted server-side).
class AppNavigator {
  AppNavigator._();

  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  /// Set once a 401 has been handled, so a screen firing several requests in
  /// parallel does not enqueue the login screen more than once.
  static bool _sessionExpired = false;

  static bool get sessionExpired => _sessionExpired;

  static void resetSession() => _sessionExpired = false;

  static void onUnauthorized(String loginRoute) {
    if (_sessionExpired) return;
    _sessionExpired = true;
    key.currentState?.pushNamedAndRemoveUntil(loginRoute, (_) => false);
  }
}
