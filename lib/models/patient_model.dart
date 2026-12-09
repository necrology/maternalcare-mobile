import 'dart:convert';

/// Patient model representing a maternal health record
class Patient {
  final String id;
  final String nik;
  final String namaLengkap;
  final String jenisKelamin;
  final DateTime? tanggalLahir;
  final String? noHp;
  final String? alamat;
  final String? pendidikan;
  final String? pekerjaan;
  final String? agama;
  final String? golonganDarrah;
  final String? maritalStatus;
  final String? spouseName;
  final String? spbtCode; // Satuan Penyuluhan Tenaga Keluarga Berencana
  final String? kelurahan;
  final String? kecamatan;
  final String? kabupaten;
  final int? paritas;
  final int? jumlahKehamilan;
  final int? jumlahPersalinan;
  final int? jumlahAnakHidup;
  final String? riwayatAbortus;
  final String? hpht; // Hari Pertama Haid Terakhir
  final String? hpl;  // Tanggal Perkiraan Persalinan
  final double? tinggiFundus;
  final String? status; // aktif, selesai, melahirkan
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Patient({
    this.id = '',
    this.nik = '',
    this.namaLengkap = '',
    this.jenisKelamin = '',
    this.tanggalLahir,
    this.noHp,
    this.alamat,
    this.pendidikan,
    this.pekerjaan,
    this.agama,
    this.golonganDarrah,
    this.maritalStatus,
    this.spouseName,
    this.spbtCode,
    this.kelurahan,
    this.kecamatan,
    this.kabupaten,
    this.paritas,
    this.jumlahKehamilan,
    this.jumlahPersalinan,
    this.jumlahAnakHidup,
    this.riwayatAbortus,
    this.hpht,
    this.hpl,
    this.tinggiFundus,
    this.status = 'aktif',
    this.createdAt,
    this.updatedAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: json['id']?.toString() ?? '',
        nik: json['nik'] ?? '',
        namaLengkap: json['nama_lengkap'] ?? '',
        jenisKelamin: json['jenis_kelamin'] ?? '',
        tanggalLahir: _parseDate(json['tanggal_lahir']),
        noHp: json['no_hp'],
        alamat: json['alamat'],
        pendidikan: json['pendidikan'],
        pekerjaan: json['pekerjaan'],
        agama: json['agama'],
        golonganDarrah: json['golongan_darah'],
        maritalStatus: json['marital_status'],
        spouseName: json['spouse_name'],
        spbtCode: json['spbt_code'],
        kelurahan: json['kelurahan'],
        kecamatan: json['kecamatan'],
        kabupaten: json['kabupaten'],
        paritas: _toInt(json['paritas']),
        jumlahKehamilan: _toInt(json['jumlah_kehamilan']),
        jumlahPersalinan: _toInt(json['jumlah_persalinan']),
        jumlahAnakHidup: _toInt(json['jumlah_anak_hidup']),
        riwayatAbortus: json['riwayat_abortus'],
        hpht: json['hpht'],
        hpl: json['hpl'],
        tinggiFundus: _toDouble(json['tinggi_fundus']),
        status: json['status'] ?? 'aktif',
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nik': nik,
        'nama_lengkap': namaLengkap,
        'jenis_kelamin': jenisKelamin,
        if (tanggalLahir != null) 'tanggal_lahir': tanggalLahir!.toIso8601String(),
        'no_hp': noHp,
        'alamat': alamat,
        'pendidikan': pendidikan,
        'pekerjaan': pekerjaan,
        'agama': agama,
        'golongan_darah': golonganDarrah,
        'marital_status': maritalStatus,
        'spouse_name': spouseName,
        'spbt_code': spbtCode,
        'kelurahan': kelurahan,
        'kecamatan': kecamatan,
        'kabupaten': kabupaten,
        'paritas': paritas,
        'jumlah_kehamilan': jumlahKehamilan,
        'jumlah_persalinan': jumlahPersalinan,
        'jumlah_anak_hidup': jumlahAnakHidup,
        'riwayat_abortus': riwayatAbortus,
        'hpht': hpht,
        'hpl': hpl,
        'tinggi_fundus': tinggiFundus,
        'status': status,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      };

  String get trimester {
    if (hpht == null || hpht!.isEmpty) return '-';
    final hphtDate = DateTime.tryParse(hpht!);
    if (hphtDate == null) return '-';
    final weeks = DateTime.now().difference(hphtDate).inDays ~/ 7;
    if (weeks < 13) return 'Trimester 1';
    if (weeks < 28) return 'Trimester 2';
    return 'Trimester 3';
  }

  @override
  String toString() => 'Patient($namaLengkap, $nik)';

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is String) return double.tryParse(value);
    if (value is int) return value.toDouble();
    return null;
  }
}

List<Patient> patientsFromJson(String str) =>
    List<Patient>.from(json.decode(str).map((x) => Patient.fromJson(x)));

String patientsToJson(List<Patient> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));
