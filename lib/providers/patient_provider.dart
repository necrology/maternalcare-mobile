import 'package:flutter/material.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/models/patient_model.dart' show Patient;
import 'package:maternalcare/services/api_service.dart';

/// Alias for backward compatibility with screen imports
typedef PatientModel = Patient;

class PatientProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = false;
  bool _loaded = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Patient> get patients => _patients;
  List<PatientModel> get patientModels => _patients;
  Patient? get selectedPatient => _selectedPatient;
  bool get isLoading => _isLoading;

  /// True once `fetchPatients` has finished at least once, so screens can
  /// tell "still loading" apart from "the server returned no patient".
  bool get loaded => _loaded;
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
      final response = await _apiService.get('/pasien', queryParameters: {'limit': 100});
      if (response.statusCode == 200) {
        _patients = _extractItems(response.data)
            .map((json) => PatientModel.fromJson(json as Map<String, dynamic>))
            .toList();
        // A recovered connection must not leave a stale error on screen.
        _errorMessage = null;
      } else {
        _setError('Gagal memuat data pasien');
      }
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
    } finally {
      _loaded = true;
      _setLoading(false);
    }
  }

  /// Unwraps the API envelope: { data: { items: [...] } }
  List _extractItems(dynamic body) {
    if (body is Map) {
      final data = body['data'];
      if (data is Map && data['items'] is List) return data['items'] as List;
      if (data is List) return data;
      if (body['items'] is List) return body['items'] as List;
      return const [];
    }
    if (body is List) return body;
    return const [];
  }

  Map<String, dynamic> _unwrapObject(dynamic body) {
    if (body is Map) {
      final data = body['data'];
      if (data is Map) return Map<String, dynamic>.from(data);
      return Map<String, dynamic>.from(body);
    }
    return <String, dynamic>{};
  }

  Future<void> loadDetail(String id) async {
    _setLoading(true);
    try {
      final response = await _apiService.get('/pasien/$id');
      if (response.statusCode == 200 && response.data != null) {
        final payload = _unwrapObject(response.data);
        if (payload.isNotEmpty) {
          _selectedPatient = PatientModel.fromJson(payload);
          notifyListeners();
        }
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
        _setError(_messageOf(response.data, 'Gagal menyimpan pasien'));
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
        _setError(_messageOf(response.data, 'Gagal memperbarui pasien'));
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
        _setError(_messageOf(response.data, 'Gagal menghapus pasien'));
        return false;
      }
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    }
  }

  /// Records a new ANC visit for the given patient.
  Future<bool> createMonitoring(String patientId, Monitoring record) async {
    try {
      final response = await _apiService.post(
        '/pasien/$patientId/monitoring',
        data: record.toJson(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) return true;
      _setError(_messageOf(response.data, 'Gagal menyimpan kunjungan'));
      return false;
    } catch (e) {
      _setError('Tidak dapat terhubung ke server');
      return false;
    }
  }

  /// Extracts a human-readable message from an API error envelope.
  String _messageOf(dynamic body, String fallback) {
    if (body is Map && body['message'] != null) return body['message'].toString();
    return fallback;
  }

  void selectPatient(String id) {
    for (final p in _patients) {
      if (p.id.toString() == id) {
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

  /// Drops all cached data. Called when the signed-in account changes so a
  /// stale patient list cannot leak into the next session.
  void reset() {
    _patients = [];
    _selectedPatient = null;
    _errorMessage = null;
    _loaded = false;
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
