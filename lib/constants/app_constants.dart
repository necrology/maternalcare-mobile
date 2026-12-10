/// Application-wide constants
///
/// API base URL can be overridden at build time:
///   flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1
class AppConstants {
  AppConstants._();

  /// Production API (served through the Cloudflare-fronted VPS).
  static const String _prodApiUrl =
      'https://api.maulana-gandawijaya.my.id/api/v1';

  /// Local development fallbacks:
  ///   Android emulator -> 10.0.2.2 maps to the host machine
  ///   Others           -> localhost
  static const String _emulatorApiUrl = 'http://10.0.2.2:8090/api/v1';
  static const String _localApiUrl = 'http://localhost:8090/api/v1';

  /// Compile-time override wins, then production, then local.
  static const String apiUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _prodApiUrl,
  );

  /// Development helper — pass to ApiService(baseUrl: ...) if needed.
  static const String devApiUrl = _emulatorApiUrl;

  static const int apiTimeoutSeconds = 30;

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'current_user';
  static const String isLoggedInKey = 'is_logged_in';

  // Pagination
  static const int pageSize = 20;

  // Date Format Patterns
  static const String dateFormatId = 'dd MMMM yyyy';
  static const String dateTimeFormatId = 'dd MMMM yyyy, HH:mm';
  static const String isoDateFormat = "yyyy-MM-dd'T'HH:mm:ss";

  // ANC (Antenatal Care) Schedule — recommended visits per WHO
  /// Minimum 8 contacts as per WHO 2016 guidelines
  static const int minAncVisits = 8;

  // Pregnancy duration in weeks
  static const int fullTermWeeks = 40;
  static const int earlyTermWeeks = 37;

  // Permissions
  static const List<String> notificationPermissions = [
    'android.permission.POST_NOTIFICATIONS',
  ];
}
