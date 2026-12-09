import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/widgets/custom_text_field.dart';
import 'package:maternalcare/widgets/custom_button.dart';

class TambahMonitoringScreen extends StatefulWidget {
  const TambahMonitoringScreen({super.key});

  @override
  State<TambahMonitoringScreen> createState() => _TambahMonitoringScreenState();
}

class _TambahMonitoringScreenState extends State<TambahMonitoringScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bpSistolikController = TextEditingController();
  final _bpDiastolikController = TextEditingController();
  final _beratBadanController = TextEditingController();
  final _lilaController = TextEditingController();
  final _njjaController = TextEditingController();
  final _tfuController = TextEditingController();
  final _keluhanController = TextEditingController();
  final _ketController = TextEditingController();

  String _kunjunganKe = '1';
  String _ttVaksin = 'Belum';
  String _tabletBesi = '0';
  String _pemeriksaanLeher = 'Tidak';
  String _penilaianFetalWellness = 'Reaktif';

  List<String> get _kunjunganOptions => List.generate(8, (i) => '${i + 1}');
  List<String> get _ttOptions => ['Belum', 'Ke-1', 'Ke-2', 'Lengkap'];
  List<String> get _fwOptions => ['Reaktif', 'Non-Reaktif', 'Tidak Diketahui'];

  bool _isHighRisk = false;

  void _hitungRisiko() {
    final systolic = double.tryParse(_bpSistolikController.text);
    final diastolic = double.tryParse(_bpDiastolikController.text);
    final lila = double.tryParse(_lilaController.text);

    _isHighRisk = false;
    if (systolic != null && systolic >= 140) _isHighRisk = true;
    if (diastolic != null && diastolic >= 90) _isHighRisk = true;
    if (lila != null && lila < 23.0) _isHighRisk = true;

    if (mounted) setState(() {});
  }

  Future<void> _saveMonitoring() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<PatientProvider>();
    final patientId = provider.selectedPatient?.id;
    if (patientId == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih pasien terlebih dahulu')));
      return;
    }

    // Simulate saving monitoring record via API
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isHighRisk ? 'Monitoring disimpan + Peringatan risiko tinggi!' : 'Monitoring berhasil disimpan',
        ),
        backgroundColor: _isHighRisk ? Colors.orange : Colors.green,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _bpSistolikController.dispose();
    _bpDiastolikController.dispose();
    _beratBadanController.dispose();
    _lilaController.dispose();
    _njjaController.dispose();
    _tfuController.dispose();
    _keluhanController.dispose();
    _ketController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kunjungan ANC Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isHighRisk)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [Icon(Icons.warning_amber, color: Colors.orange.shade700), const SizedBox(width: 8), const Text('⚠ Perhatian: Risiko Tinggi terdeteksi!', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),],
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Informasi Kunjungan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _kunjunganKe,
                        decoration: const InputDecoration(labelText: 'Kunjungan ke-', prefixIcon: Icon(Icons.numbers), hintText: 'Pilih'),
                        items: _kunjunganOptions.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                        onChanged: (v) => setState(() => _kunjunganKe = v!),
                        validator: (v) => (v == null) ? 'Wajib dipilih' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pemeriksaan Fisik', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _bpSistolikController,
                              labelText: 'TD Sistolik',
                              prefixIcon: Icons.favorite,
                              keyboardType: TextInputType.number,
                              suffixText: 'mmHg',
                              validator: (v) => (v == null || v.isEmpty) ? 'Wajib isi' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              controller: _bpDiastolikController,
                              labelText: 'TD Diastolik',
                              prefixIcon: Icons.favorite,
                              keyboardType: TextInputType.number,
                              suffixText: 'mmHg',
                              validator: (v) => (v == null || v.isEmpty) ? 'Wajib isi' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _beratBadanController, labelText: 'Berat Badan (kg)', prefixIcon: Icons.scale, keyboardType: TextInputType.number, validator: (v) => (v == null || v.isEmpty) ? 'Wajib isi' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _lilaController, labelText: 'LILA (cm)', prefixIcon: Icons.straighten, keyboardType: TextInputType.number, suffixText: 'cm', onSaved: (v) => _hitungRisiko(), validator: (v) => (v == null || v.isEmpty) ? 'Wajib isi' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _njjaController, labelText: 'Nadu Jantung Janin (ctx/min)', prefixIcon: Icons.favorite, keyboardType: TextInputType.number, validator: (v) => (v == null || v.isEmpty) ? 'Wajib isi' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _tfuController, labelText: 'Tinggi Fundus Uteri (cm)', prefixIcon: Icons.height, keyboardType: TextInputType.number, validator: (v) => (v == null || v.isEmpty) ? 'Opsional' : null),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Suplementasi & Vaksinasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _ttVaksin,
                        decoration: const InputDecoration(labelText: 'Imunisasi TT', prefixIcon: Icon(Icons.vaccines)),
                        items: _ttOptions.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                        onChanged: (v) => setState(() => _ttVaksin = v!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _tabletBesi,
                        decoration: const InputDecoration(labelText: 'Tablet Zat Besi', prefixIcon: Icon(Icons.medication)),
                        items: ['0', ...List.generate(29, (i) => '${i + 1}')].map((o) => DropdownMenuItem(value: o, child: Text('$o tablet'))).toList(),
                        onChanged: (v) => setState(() => _tabletBesi = v!),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Keluhan & Pemeriksaan Tambahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _keluhanController, labelText: 'Keluhan', prefixIcon: Icons.favorite, maxLines: 2),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _pemeriksaanLeher,
                        decoration: const InputDecoration(labelText: 'Pemeriksaan Leher Rahim', prefixIcon: Icon(Icons.pregnant_woman)),
                        items: const [DropdownMenuItem(value: 'Tidak', child: Text('Tidak Dilakukan')), DropdownMenuItem(value: 'Ya', child: Text('Ya Dilakukan'))],
                        onChanged: (v) => setState(() => _pemeriksaanLeher = v!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _penilaianFetalWellness,
                        decoration: const InputDecoration(labelText: 'Penilaian Fetal Wellness', prefixIcon: Icon(Icons.child_care)),
                        items: _fwOptions.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                        onChanged: (v) => setState(() => _penilaianFetalWellness = v!),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _ketController, labelText: 'Tes Ketona (opsional)', prefixIcon: Icons.science),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(text: 'Simpan Monitoring', onPressed: _saveMonitoring),
              const SizedBox(height: 16),
              Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal'))),
            ],
          ),
        ),
      ),
    );
  }
}
