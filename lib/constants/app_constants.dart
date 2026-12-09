/// Application-wide constants
class AppConstants {
  AppConstants._();

  // API Configuration
  /// Android emulator localhost equivalent; change for production
  static const String apiUrl = 'http://10.0.2.2:8080/api/v1';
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
