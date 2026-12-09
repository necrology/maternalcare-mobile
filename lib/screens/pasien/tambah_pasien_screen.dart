import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/models/patient_model.dart' show Patient;
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/widgets/custom_text_field.dart';
import 'package:maternalcare/widgets/custom_button.dart';

class TambahPasienScreen extends StatefulWidget {
  const TambahPasienScreen({super.key});

  @override
  State<TambahPasienScreen> createState() => _TambahPasienScreenState();
}

class _TambahPasienScreenState extends State<TambahPasienScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _alamatController = TextEditingController();
  final _hpController = TextEditingController();
  final _pendidikanController = TextEditingController();
  final _pekerjaanController = TextEditingController();
  final _agamaController = TextEditingController();
  final _golDarahController = TextEditingController();
  final _pasanganNamaController = TextEditingController();
  final _tanggalLahirController = TextEditingController();
  final _hphtController = TextEditingController();
  final _kecamatanController = TextEditingController();
  final _kelurahanController = TextEditingController();
  final _kabupatenController = TextEditingController();

  String _jenisKelamin = 'Perempuan';
  String _statusPernikahan = 'Kawin';
  int _paritas = 0;
  int _jumlahKehamilan = 0;
  int _jumlahPersalinan = 0;
  int _jumlahAnakHidup = 0;
  String _riwayatAbortus = 'Tidak';
  double? _tinggiFundus;
  String _metodePenentuUmur = 'HPHT';
  DateTime? _hplDate;

  List<String> get _golonganDarahList => ['A', 'B', 'AB', 'O', 'Belum Dicek'];
  List<String> get _pendidikanList => ['Tidak Pernah Sekolah', 'SD', 'SMP', 'SMA', 'D3', 'S1', 'S2', 'S3'];
  List<String> get _agamaList => ['Islam', 'Kristen', 'Katolik', 'Hindu', 'Buddha', 'Konghucu'];
  List<String> get _statusPernikahanList => ['Kawin', 'Tidak Kawin'];

  Future<void> _pilihTanggal(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('dd MMMM yyyy').format(picked);
      });
    }
  }

  Future<void> _pilihHpht() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _hphtController.text = DateFormat('dd MMMM yyyy').format(picked);
        _hplDate = picked.add(const Duration(days: 280));
      });
    }
  }

  Future<void> _simpanPasien() async {
    if (!_formKey.currentState!.validate()) return;

    final patient = Patient(
      nik: _nikController.text.trim(),
      namaLengkap: _namaController.text.trim(),
      jenisKelamin: _jenisKelamin,
      tanggalLahir: _tanggalLahirController.text.isNotEmpty
          ? DateFormat('dd MMMM yyyy', 'id_ID').parse(_tanggalLahirController.text)
          : null,
      noHp: _hpController.text.trim().isEmpty ? null : _hpController.text.trim(),
      alamat: _alamatController.text.trim().isEmpty ? null : _alamatController.text.trim(),
      pendidikan: _pendidikanController.text.trim().isEmpty ? null : _pendidikanController.text.trim(),
      pekerjaan: _pekerjaanController.text.trim().isEmpty ? null : _pekerjaanController.text.trim(),
      agama: _agamaController.text.trim().isEmpty ? null : _agamaController.text.trim(),
      golonganDarrah: _golDarahController.text.trim().isEmpty ? null : _golDarahController.text.trim(),
      maritalStatus: _statusPernikahan,
      spouseName: _pasanganNamaController.text.trim().isEmpty ? null : _pasanganNamaController.text.trim(),
      kelurahan: _kelurahanController.text.trim().isEmpty ? null : _kelurahanController.text.trim(),
      kecamatan: _kecamatanController.text.trim().isEmpty ? null : _kecamatanController.text.trim(),
      kabupaten: _kabupatenController.text.trim().isEmpty ? null : _kabupatenController.text.trim(),
      paritas: _paritas,
      jumlahKehamilan: _jumlahKehamilan,
      jumlahPersalinan: _jumlahPersalinan,
      jumlahAnakHidup: _jumlahAnakHidup,
      riwayatAbortus: _riwayatAbortus == 'Ya' ? 'Ya' : null,
      hpht: _hphtController.text.trim().isEmpty ? null : _hphtController.text.trim(),
      hpl: _hplDate != null ? DateFormat('yyyy-MM-dd').format(_hplDate!) : null,
      tinggiFundus: _tinggiFundus,
      status: 'aktif',
    );

    final success = await context.read<PatientProvider>().createPatient(patient);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data pasien berhasil disimpan')),
      );
      Navigator.of(context).pop(RouteConstants.pasienList);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<PatientProvider>().errorMessage ?? 'Gagal menyimpan')),
      );
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _alamatController.dispose();
    _hpController.dispose();
    _pendidikanController.dispose();
    _pekerjaanController.dispose();
    _agamaController.dispose();
    _golDarahController.dispose();
    _pasanganNamaController.dispose();
    _tanggalLahirController.dispose();
    _hphtController.dispose();
    _kecamatanController.dispose();
    _kelurahanController.dispose();
    _kabupatenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pasien Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Data Pribadi ---
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Data Pribadi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      CustomTextField(controller: _nikController, labelText: 'NIK (16 digit)', prefixIcon: Icons.credit_card, maxLength: 16, validator: (v) {
                        if (v == null || v.isEmpty) return 'Wajib diisi';
                        if (v.length != 16) return 'NIK harus 16 digit';
                        return null;
                      }),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _namaController, labelText: 'Nama Lengkap', prefixIcon: Icons.person, validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => _pilihTanggal(_tanggalLahirController),
                        child: AbsorbPointer(
                          child: CustomTextField(controller: _tanggalLahirController, labelText: 'Tempat, Tanggal Lahir', prefixIcon: Icons.cake, suffixIcon: Icons.calendar_today),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _jenisKelamin,
                        decoration: const InputDecoration(labelText: 'Jenis Kelamin', prefixIcon: Icon(Icons.woman)),
                        items: const [DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan'))],
                        onChanged: (v) => setState(() => _jenisKelamin = v!),
                        validator: (v) => (v == null) ? 'Wajib dipilih' : null,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _hpController, labelText: 'No. HP / WhatsApp', prefixIcon: Icons.phone, validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _agamaController.text.isEmpty ? null : _agamaController.text,
                        decoration: const InputDecoration(labelText: 'Agama', prefixIcon: Icon(Icons.self_improvement)),
                        items: _agamaList.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                        onChanged: (v) => setState(() => _agamaController.text = v!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _pendidikanController.text.isEmpty ? null : _pendidikanController.text,
                        decoration: const InputDecoration(labelText: 'Pendidikan', prefixIcon: Icon(Icons.school)),
                        items: _pendidikanList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                        onChanged: (v) => setState(() => _pendidikanController.text = v!),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _pekerjaanController, labelText: 'Pekerjaan', prefixIcon: Icons.work_outline),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _golDarahController.text.isEmpty ? null : _golDarahController.text,
                        decoration: const InputDecoration(labelText: 'Golongan Darah', prefixIcon: Icon(Icons.bloodtype)),
                        items: _golonganDarahList.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                        onChanged: (v) => setState(() => _golDarahController.text = v!),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _alamatController, labelText: 'Alamat', prefixIcon: Icons.home, maxLines: 3),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // --- Data Obstetri & Keluarga ---
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Data Obstetri & Keluarga', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      CustomTextField(controller: _pasanganNamaController, labelText: 'Nama Pasangan', prefixIcon: Icons.person_outline),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _statusPernikahan,
                        decoration: const InputDecoration(labelText: 'Status Pernikahan', prefixIcon: Icon(Icons.favorite_border)),
                        items: _statusPernikahanList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) => setState(() => _statusPernikahan = v!),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _kelurahanController, labelText: 'Kelurahan/Desa', prefixIcon: Icons.location_city),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _kecamatanController, labelText: 'Kecamatan', prefixIcon: Icons.location_city),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _kabupatenController, labelText: 'Kabupaten/Kota', prefixIcon: Icons.location_city),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: _paritas.toString(),
                              decoration: const InputDecoration(labelText: 'Paritas', prefixIcon: Icon(Icons.people)),
                              keyboardType: TextInputType.number,
                              validator: (v) => null,
                              onChanged: (v) => _paritas = int.tryParse(v) ?? 0,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              initialValue: _jumlahKehamilan.toString(),
                              decoration: const InputDecoration(labelText: 'Jumlah Kehamilan', prefixIcon: Icon(Icons.pregnant_woman)),
                              keyboardType: TextInputType.number,
                              validator: (v) => null,
                              onChanged: (v) => _jumlahKehamilan = int.tryParse(v) ?? 0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: _jumlahPersalinan.toString(),
                              decoration: const InputDecoration(labelText: 'Jumlah Persalinan', prefixIcon: Icon(Icons.child_care)),
                              keyboardType: TextInputType.number,
                              validator: (v) => null,
                              onChanged: (v) => _jumlahPersalinan = int.tryParse(v) ?? 0,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              initialValue: _jumlahAnakHidup.toString(),
                              decoration: const InputDecoration(labelText: 'Jumlah Anak Hidup', prefixIcon: Icon(Icons.face)),
                              keyboardType: TextInputType.number,
                              validator: (v) => null,
                              onChanged: (v) => _jumlahAnakHidup = int.tryParse(v) ?? 0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _riwayatAbortus,
                        decoration: const InputDecoration(labelText: 'Riwayat Abortus', prefixIcon: Icon(Icons.warning_amber)),
                        items: const [
                          DropdownMenuItem(value: 'Tidak', child: Text('Tidak')),
                          DropdownMenuItem(value: 'Ya', child: Text('Ya')),
                        ],
                        onChanged: (v) => setState(() => _riwayatAbortus = v!),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // --- Data Kehamilan ---
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Data Kehamilan Saat Ini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _pilihHpht,
                        child: AbsorbPointer(
                          child: CustomTextField(controller: _hphtController, labelText: 'Hari Pertama Haid Terakhir (HPHT)', prefixIcon: Icons.date_range, suffixIcon: Icons.calendar_today),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_hplDate != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            'HPL Perkiraan: ${DateFormat('dd MMMM yyyy').format(_hplDate!)}',
                            style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.w500),
                          ),
                        ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: TextEditingController(text: _tinggiFundus?.toString() ?? ''), labelText: 'Tinggi Fundus Uteri (cm)', prefixIcon: Icons.height, keyboardType: TextInputType.number, onSaved: (v) => _tinggiFundus = double.tryParse(v ?? '')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(text: 'Simpan Data Pasien', onPressed: _simpanPasien),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
