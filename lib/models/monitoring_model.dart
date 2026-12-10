/// Monitoring record — mirrors `monitoring_ancs` in the Go API.
class Monitoring {
  final int id;
  final int patientId;
  final DateTime visitDate;
  final int gestationalWeek;
  final double? uterineHeight;
  final int? bpSystolic;
  final int? bpDiastolic;
  final int? heartRate;
  final double? temperature;
  final int? respiratoryRate;
  final int? spo2;
  final int? djj;
  final String rbu;
  final double? hbLevel;
  final int? fetalHeartRate;
  final bool vaccinationTt;
  final bool tetanusToxoidDone;
  final bool fever;
  final bool headache;
  final bool edema;
  final String symptoms;
  final String complications;
  final String recommendation;
  final String notes;
  final DateTime? createdAt;

  /// Server-computed triage (MonitoringView in the Go API). The client's
  /// [triaseOf] mirrors the same rules, so these are a cross-check.
  final String serverStatus;
  final List<String> serverReasons;
  final double? map;

  Monitoring({
    this.id = 0,
    this.patientId = 0,
    required this.visitDate,
    this.gestationalWeek = 0,
    this.uterineHeight,
    this.bpSystolic,
    this.bpDiastolic,
    this.heartRate,
    this.temperature,
    this.respiratoryRate,
    this.spo2,
    this.djj,
    this.rbu = '',
    this.hbLevel,
    this.fetalHeartRate,
    this.vaccinationTt = false,
    this.tetanusToxoidDone = false,
    this.fever = false,
    this.headache = false,
    this.edema = false,
    this.symptoms = '',
    this.complications = '',
    this.recommendation = '',
    this.notes = '',
    this.createdAt,
    this.serverStatus = '',
    this.serverReasons = const [],
    this.map,
  });

  factory Monitoring.fromJson(Map<String, dynamic> json) => Monitoring(
        id: _toInt(json['id']) ?? 0,
        patientId: _toInt(json['patient_id']) ?? 0,
        visitDate: _parseDate(json['visit_date']) ?? DateTime.now(),
        gestationalWeek: _toInt(json['gestational_week']) ?? 0,
        uterineHeight: _toDouble(json['uterine_height']),
        bpSystolic: _toInt(json['bp_systolic']),
        bpDiastolic: _toInt(json['bp_diastolic']),
        heartRate: _toInt(json['heart_rate']),
        temperature: _toDouble(json['temperature']),
        respiratoryRate: _toInt(json['respiratory_rate']),
        spo2: _toInt(json['spo2']),
        djj: _toInt(json['djj']),
        rbu: (json['rbu'] ?? '').toString(),
        hbLevel: _toDouble(json['hb_level']),
        fetalHeartRate: _toInt(json['fetal_heart_rate']),
        vaccinationTt: json['vaccination_tt'] == true,
        tetanusToxoidDone: json['tetanus_toxoid_done'] == true,
        fever: json['fever'] == true,
        headache: json['headache'] == true,
        edema: json['edema'] == true,
        symptoms: (json['symptoms'] ?? '').toString(),
        complications: (json['complications'] ?? '').toString(),
        recommendation: (json['recommendation'] ?? '').toString(),
        notes: (json['notes'] ?? '').toString(),
        createdAt: _parseDate(json['created_at']),
        serverStatus: (json['status'] ?? '').toString(),
        serverReasons: (json['reasons'] is List)
            ? (json['reasons'] as List).map((e) => e.toString()).toList()
            : const [],
        map: _toDouble(json['map']),
      );

  /// Payload accepted by POST /pasien/:id/monitoring.
  Map<String, dynamic> toJson() => {
        'visit_date': _isoDate(visitDate),
        'gestational_week': gestationalWeek,
        if (bpSystolic != null) 'bp_systolic': bpSystolic,
        if (bpDiastolic != null) 'bp_diastolic': bpDiastolic,
        if (heartRate != null) 'heart_rate': heartRate,
        if (temperature != null) 'temperature': temperature,
        if (respiratoryRate != null) 'respiratory_rate': respiratoryRate,
        if (spo2 != null) 'spo2': spo2,
        if (djj != null) 'djj': djj,
        if (hbLevel != null) 'hb_level': hbLevel,
        if (uterineHeight != null) 'uterine_height': uterineHeight,
        if (rbu.isNotEmpty) 'rbu': rbu,
        'vaccination_tt': vaccinationTt,
        'tetanus_toxoid_done': tetanusToxoidDone,
        'fever': fever,
        'headache': headache,
        'edema': edema,
        'symptoms': symptoms,
        if (complications.isNotEmpty) 'complications': complications,
        if (recommendation.isNotEmpty) 'recommendation': recommendation,
        if (notes.isNotEmpty) 'notes': notes,
      };

  // ---------- Legacy getters used by existing screens ----------
  int? get tekananSistolik => bpSystolic;
  int? get tekananDiastolik => bpDiastolic;
  int? get nadiIbu => heartRate;
  double? get suhuTubuh => temperature;
  int? get lajuNapas => respiratoryRate;
  int? get nadiJantungJanin => djj;
  DateTime get tanggalKunjungan => visitDate;
  int get kunjunganKe => gestationalWeek;
  int? get beratBadan => null;

  List<String> get symptomsList => symptoms
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  bool get hasHipertensi =>
      (bpSystolic ?? 0) >= 140 || (bpDiastolic ?? 0) >= 90;

  @override
  String toString() =>
      'Monitoring(#$id, pasien $patientId, ${_isoDate(visitDate)})';

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

/// Convenience factory: last record from a list, or null.
Monitoring? latestMonitoring(List<Monitoring> list) =>
    list.isEmpty ? null : list.first;
