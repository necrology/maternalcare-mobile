import 'dart:convert';

/// Patient model — mirrors the Go API `patients` table.
class Patient {
  final int id;
  final String nik;
  final String fullName;      // nama_lengkap (legacy getter)
  final DateTime? birthDate;
  final String? phone;
  final String? address;
  final String? emergencyContact;
  final String? emergencyPhone;
  final int gravida;
  final int para;
  final bool hasHypertension;
  final bool hasDiabetes;
  final String? bloodType;
  final DateTime? lmpDate;
  final DateTime? hpl;
  final int? trimester;
  final int? pregnancyDays;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Patient({
    this.id = 0,
    this.nik = '',
    this.fullName = '',
    this.birthDate,
    this.phone,
    this.address,
    this.emergencyContact,
    this.emergencyPhone,
    this.gravida = 0,
    this.para = 0,
    this.hasHypertension = false,
    this.hasDiabetes = false,
    this.bloodType,
    this.lmpDate,
    this.hpl,
    this.trimester,
    this.pregnancyDays,
    this.status = 'aktif',
    this.createdAt,
    this.updatedAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: _toInt(json['id']) ?? 0,
        nik: (json['nik'] ?? '').toString(),
        fullName: (json['full_name'] ?? json['nama_lengkap'] ?? '').toString(),
        birthDate: _parseDate(json['birth_date']),
        phone: json['phone'] ?? json['no_hp'],
        address: json['address'] ?? json['alamat'],
        emergencyContact: json['emergency_contact'],
        emergencyPhone: json['emergency_phone'],
        gravida: _toInt(json['gravida']) ?? 0,
        para: _toInt(json['para']) ?? 0,
        hasHypertension: json['has_hypertension'] == true,
        hasDiabetes: json['has_diabetes'] == true,
        bloodType: json['blood_type'],
        lmpDate: _parseDate(json['lmp_date']),
        hpl: _parseDate(json['hpl']),
        trimester: _toInt(json['trimester']),
        pregnancyDays: _toInt(json['pregnancy_days']),
        status: (json['status'] ?? 'aktif').toString(),
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
      );

  /// Payload accepted by POST/PUT /pasien.
  Map<String, dynamic> toJson() => {
        'nik': nik,
        'full_name': fullName,
        if (birthDate != null) 'birth_date': _isoDate(birthDate!),
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
        if (emergencyContact != null) 'emergency_contact': emergencyContact,
        if (emergencyPhone != null) 'emergency_phone': emergencyPhone,
        'gravida': gravida,
        'para': para,
        'has_hypertension': hasHypertension,
        'has_diabetes': hasDiabetes,
        if (bloodType != null) 'blood_type': bloodType,
        if (lmpDate != null) 'lmp_date': _isoDate(lmpDate!),
      };

  // ---------- Convenience getters used by the UI ----------
  String get namaLengkap => fullName;
  String? get noHp => phone;
  String? get alamat => address;
  String? get golonganDarrah => bloodType;

  int get weeks {
    if (pregnancyDays != null) return pregnancyDays! ~/ 7;
    if (lmpDate != null) return DateTime.now().difference(lmpDate!).inDays ~/ 7;
    return 0;
  }

  int get trimesterValue {
    if (trimester != null) return trimester!;
    if (weeks <= 13) return 1;
    if (weeks <= 26) return 2;
    return 3;
  }

  String get hplLabel {
    if (hpl == null) return '-';
    return '${hpl!.day} ${_monthShort(hpl!.month)} ${hpl!.year}';
  }

  bool get highRisk => hasHypertension || hasDiabetes;

  Patient copyWith({String? nik, String? fullName, String? phone, String? address}) => Patient(
        id: id,
        nik: nik ?? this.nik,
        fullName: fullName ?? this.fullName,
        birthDate: birthDate,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        emergencyContact: emergencyContact,
        emergencyPhone: emergencyPhone,
        gravida: gravida,
        para: para,
        hasHypertension: hasHypertension,
        hasDiabetes: hasDiabetes,
        bloodType: bloodType,
        lmpDate: lmpDate,
        hpl: hpl,
        trimester: trimester,
        pregnancyDays: pregnancyDays,
        status: status,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  @override
  String toString() => 'Patient($fullName, $nik)';

  static String _monthShort(int m) => const [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
      ][(m - 1).clamp(0, 11)];

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null && parsed.year >= 1900) return parsed;
    }
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

/// Alias retained for older screen imports.
typedef PatientModel = Patient;

List<Patient> patientsFromJson(String str) =>
    List<Patient>.from(json.decode(str).map((x) => Patient.fromJson(x)));

String patientsToJson(List<Patient> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));
