import 'package:flutter/material.dart';
import 'package:maternalcare/models/patient_model.dart' show Patient, patientsFromJson, patientsToJson;
import 'package:maternalcare/services/api_service.dart';

/// Alias for backward compatibility with screen imports
typedef PatientModel = Patient;

class PatientProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Patient> get patients => _patients;
  List<PatientModel> get patientModels => _patients;
  Patient? get selectedPatient => _selectedPatient;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<Patient> get filteredPatients {
    if (_searchQuery.isEmpty) return _patients;
    return _patients.where((p) {
      return p.namaLengkap.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.nik.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchPatients() async {
    _setLoading(true);
    try {
      final response = await _apiService.get('/pasien');
      if (response.statusCode == 200) {
        final List data = response.data;
        _patients = data.map((json) => PatientModel.fromJson(json)).toList();
      } else {
        _setError('Gagal memuat data pasien');
      }
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadDetail(String id) async {
    _setLoading(true);
    try {
      final response = await _apiService.get('/pasien/$id');
      if (response.statusCode == 200 && response.data != null) {
        _selectedPatient = PatientModel.fromJson(response.data);
        notifyListeners();
      }
    } catch (e) {
      _setError('Gagal memuat detail pasien');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createPatient(PatientModel patient) async {
    _setLoading(true);
    try {
      final response = await _apiService.post('/pasien', data: patient.toJson());
      if (response.statusCode == 201) {
        await fetchPatients();
        return true;
      } else {
        _setError(response.data['message'] ?? 'Gagal menyimpan pasien');
        return false;
      }
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updatePatient(String id, PatientModel patient) async {
    _setLoading(true);
    try {
      final response = await _apiService.put('/pasien/$id', data: patient.toJson());
      if (response.statusCode == 200) {
        await fetchPatients();
        return true;
      } else {
        _setError(response.data['message'] ?? 'Gagal memperbarui pasien');
        return false;
      }
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deletePatient(String id) async {
    try {
      final response = await _apiService.delete('/pasien/$id');
      if (response.statusCode == 200 || response.statusCode == 204) {
        await fetchPatients();
        return true;
      } else {
        _setError(response.data['message'] ?? 'Gagal menghapus pasien');
        return false;
      }
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    }
  }

  void selectPatient(String id) {
    for (final p in _patients) {
      if (p.id == id) {
        _selectedPatient = p;
        notifyListeners();
        return;
      }
    }
  }

  void clearError() {
    _errorMessage = null;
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
}
