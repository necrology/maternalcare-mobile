/// User model for authentication & authorization.
///
/// Roles: admin | dokter | bidan | pasien.
/// The Android app serves patients only; staff use the web dashboard.
class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final int? patientId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.patientId,
    required this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id']?.toString() ?? '',
        name: json['name'] ?? json['full_name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'pasien',
        patientId: _toInt(json['patient_id']),
        createdAt: _parseDate(json['created_at']),
        updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        if (patientId != null) 'patient_id': patientId,
        'created_at': createdAt.toIso8601String(),
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      };

  /// This app is patient-only.
  bool get isPasien => role == 'pasien';

  /// Staff roles manage every patient — on the web dashboard, not this app.
  bool get isStaff => role == 'admin' || role == 'dokter' || role == 'bidan';

  @override
  String toString() => 'User($id, $name, $email, $role)';

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}
