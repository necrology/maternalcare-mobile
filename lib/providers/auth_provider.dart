import 'package:flutter/material.dart';
import 'package:maternalcare/models/user_model.dart';
import 'package:maternalcare/routes/navigator_key.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/services/local_storage.dart';

/// Authentication for the patient-only Android app.
///
/// Only role "pasien" may use this app; staff (admin/dokter/bidan) monitor
/// through the web dashboard.
class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  /// Extract the inner payload from the API envelope:
  /// { success, message, data: {...} }
  Map<String, dynamic> _unwrap(dynamic body) {
    if (body is Map<String, dynamic>) {
      final inner = body['data'];
      if (inner is Map<String, dynamic>) return inner;
      return body;
    }
    return <String, dynamic>{};
  }

  void clearError() {
    _errorMessage = null;
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService().post('/auth/login', data: {
        'email': email.trim(),
        'password': password,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final payload = _unwrap(response.data);
        final token = (payload['token'] ?? '').toString();
        if (token.isEmpty) {
          _setError('Respons login tidak valid');
          return false;
        }
        final userData = payload['user'] is Map
            ? Map<String, dynamic>.from(payload['user'])
            : <String, dynamic>{};

        final user = User.fromJson(userData);
        if (!user.isPasien) {
          _setError('Akun tenaga kesehatan hanya dapat masuk melalui dashboard web.');
          return false;
        }

        await LocalStorage.saveToken(token);
        _user = user;
        await LocalStorage.saveUser(_user!);
        AppNavigator.resetSession();

        notifyListeners();
        return true;
      }
      _setError('Email atau kata sandi salah');
      return false;
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
    String? nik,
    String? birthDate,
    String? phone,
    String? address,
    String? emergencyContact,
    String? emergencyPhone,
    String? bloodType,
    DateTime? lmpDate,
    int gravida = 0,
    int para = 0,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService().post('/auth/register', data: {
        'role': 'pasien',
        'full_name': fullName.trim(),
        'username': username.trim(),
        'email': email.trim(),
        'password': password,
        if (nik != null && nik.trim().isNotEmpty) 'nik': nik.trim(),
        if (birthDate != null && birthDate.isNotEmpty) 'birth_date': birthDate,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (address != null && address.trim().isNotEmpty) 'address': address.trim(),
        if (emergencyContact != null && emergencyContact.trim().isNotEmpty)
          'emergency_contact': emergencyContact.trim(),
        if (emergencyPhone != null && emergencyPhone.trim().isNotEmpty)
          'emergency_phone': emergencyPhone.trim(),
        if (bloodType != null && bloodType.trim().isNotEmpty) 'blood_type': bloodType.trim(),
        if (lmpDate != null) 'lmp_date': _isoDate(lmpDate),
        'gravida': gravida,
        'para': para,
      });

      if (response.statusCode == 201) {
        // Auto-login after successful registration.
        return login(email, password);
      }
      final payload = _unwrap(response.data);
      _setError(
        (response.data is Map && response.data['message'] != null)
            ? response.data['message'].toString()
            : (payload['message'] ?? 'Registrasi gagal').toString(),
      );
      return false;
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void logout() {
    _user = null;
    LocalStorage.clearAuth();
    AppNavigator.resetSession();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
