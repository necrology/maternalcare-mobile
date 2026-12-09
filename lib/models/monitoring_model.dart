import 'dart:convert';

/// Monitoring record for ANC (Antenatal Care) visits
class Monitoring {
  final String id;
  final String patientId;
  final int kunjunganKe; // Kunjungan ke berapa
  final DateTime tanggalKunjungan;
  final int? tekananSistolik;
  final int? tekananDiastolik;
  final double? beratBadan;
  final double? tinggiFundus;
  final int? nadiJantungJanin;
  final String? lila; // Lingkar Lengan Atas
  final String? statusGizi; // baik, kurang, risiko
  final String? keluhansGejala;
  final bool? imunisasiTT;
  final bool? tabletBesi;
  final int? jumlahTabletBesi;
  final String? temuan;
  final String? tindakan;
  final String? rujukan;
  final String? dokterBidan;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Monitoring({
    this.id = '',
    this.patientId = '',
    this.kunjunganKe = 0,
    required this.tanggalKunjungan,
    this.tekananSistolik,
    this.tekananDiastolik,
    this.beratBadan,
    this.tinggiFundus,
    this.nadiJantungJanin,
    this.lila,
    this.statusGizi,
    this.keluhansGejala,
    this.imunisasiTT,
    this.tabletBesi,
    this.jumlahTabletBesi,
    this.temuan,
    this.tindakan,
    this.rujukan,
    this.dokterBidan,
    this.createdAt,
    this.updatedAt,
  });

  factory Monitoring.fromJson(Map<String, dynamic> json) => Monitoring(
        id: json['id']?.toString() ?? '',
        patientId: json['patient_id']?.toString() ?? '',
        kunjunganKe: _toInt(json['kunjungan_ke']) ?? 0,
        tanggalKunjungan: _parseDate(json['tanggal_kunjungan']) ?? DateTime.now(),
        tekananSistolik: _toInt(json['tekanan_sistolik']),
        tekananDiastolik: _toInt(json['tekanan_diastolik']),
        beratBadan: _toDouble(json['berat_badan']),
        tinggiFundus: _toDouble(json['tinggi_fundus']),
        nadiJantungJanin: _toInt(json['nadi_jantung_janin']),
        lila: json['lila'],
        statusGizi: json['status_gizi'],
        keluhansGejala: json['keluhan_gejala'],
        imunisasiTT: json['imunisasi_tt'],
        tabletBesi: json['tablet_besi'],
        jumlahTabletBesi: _toInt(json['jumlah_tablet_besi']),
        temuan: json['temuan'],
        tindakan: json['tindakan'],
        rujukan: json['rujukan'],
        dokterBidan: json['dokter_bidan'],
        createdAt: _parseDate(json['created_at']),
        updatedAt: _parseDate(json['updated_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        'kunjungan_ke': kunjunganKe,
        'tanggal_kunjungan': tanggalKunjungan.toIso8601String(),
        'tekanan_sistolik': tekananSistolik,
        'tekanan_diastolik': tekananDiastolik,
        'berat_badan': beratBadan,
        'tinggi_fundus': tinggiFundus,
        'nadi_jantung_janin': nadiJantungJanin,
        'lila': lila,
        'status_gizi': statusGizi,
        'keluhan_gejala': keluhansGejala,
        'imunisasi_tt': imunisasiTT,
        'tablet_besi': tabletBesi,
        'jumlah_tablet_besi': jumlahTabletBesi,
        'temuan': temuan,
        'tindakan': tindakan,
        'rujukan': rujukan,
        'dokter_bidan': dokterBidan,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      };

  /// Check if blood pressure is hypertensive
  bool get hasHipertensi {
    if (tekananSistolik == null || tekananDiastolik == null) return false;
    return tekananSistolik! >= 140 || tekananDiastolik! >= 90;
  }

  /// Calculate BMI approximation from weight
  double? get bmi {
    if (beratBadan == null) return null;
    // This would need height for accurate BMI — placeholder
    return beratBadan!.toDouble(); // simplified for now — needs height for accurate BMI
  }

  @override
  String toString() => 'Monitoring(kunjungan $kunjunganKe pada ${tanggalKunjungan.day}/${tanggalKunjungan.month}/${tanggalKunjungan.year})';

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

List<Monitoring> monitoringsFromJson(String str) =>
    List<Monitoring>.from(json.decode(str).map((x) => Monitoring.fromJson(x)));

String monitoringsToJson(List<Monitoring> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));
