import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:maternalcare/models/user_model.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/services/local_storage.dart';
import 'package:provider/provider.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  void clearError() {
    _errorMessage = null;
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService().post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final token = data['token'] ?? '';
        final userData = data['user'] ?? {};

        await LocalStorage.saveToken(token);
        _user = User.fromJson(userData);
        await LocalStorage.saveUser(_user!);

        notifyListeners();
        return true;
      } else {
        _setError('Email atau kata sandi salah');
        return false;
      }
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService().post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      });

      if (response.statusCode == 201) {
        // Auto-login after successful registration
        return login(email, password);
      } else {
        _setError(response.data['message'] ?? 'Registrasi gagal');
        return false;
      }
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
}
