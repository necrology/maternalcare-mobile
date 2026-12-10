import 'package:flutter/material.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/services/api_service.dart';

/// Manages ANC monitoring CRUD state
class MonitoringProvider extends ChangeNotifier {
  final ApiService _apiService;

  MonitoringProvider(this._apiService);

  List<Monitoring> _records = [];
  Monitoring? _selectedRecord;
  bool _isLoading = false;
  String? _error;

  List<Monitoring> get records => _records;
  Monitoring? get selectedRecord => _selectedRecord;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch monitoring for a patient
  Future<void> fetchMonitorings(String patientId) async {
    _setLoading(true);
    _error = null;
    try {
      final response = await _apiService.get('/pasien/$patientId/monitoring');
      if (response.statusCode == 200) {
        _records = _extractList(response.data)
            .map((e) => Monitoring.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Create a new monitoring record
  Future<bool> createMonitoring(String patientId, Monitoring record) async {
    _setLoading(true);
    _error = null;
    try {
      final response = await _apiService.post(
        '/pasien/$patientId/monitoring',
        data: record.toJson(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchMonitorings(patientId);
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Update an existing monitoring record
  Future<bool> updateMonitoring(String patientId, String monitoringId, Monitoring record) async {
    _setLoading(true);
    _error = null;
    try {
      final response = await _apiService.put(
        '/pasien/$patientId/monitoring/$monitoringId',
        data: record.toJson(),
      );
      if (response.statusCode == 200) {
        await fetchMonitorings(patientId);
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Select a record to view detail
  void selectRecord(Monitoring record) {
    _selectedRecord = record;
    notifyListeners();
  }

  /// Get hypertensive records count
  int get hipertensiCount => _records.where((r) => r.hasHipertensi).length;

  /// Unwraps { data: [...] } or { data: { items: [...] } } envelopes.
  List _extractList(dynamic body) {
    if (body is Map) {
      final data = body['data'];
      if (data is List) return data;
      if (data is Map && data['items'] is List) return data['items'] as List;
      return const [];
    }
    if (body is List) return body;
    return const [];
  }

  void _setLoading(bool value) => _isLoading = value;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedRecord = null;
    notifyListeners();
  }
}
