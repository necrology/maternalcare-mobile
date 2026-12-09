import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/models/patient_model.dart' show Patient;
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/widgets/custom_text_field.dart';
import 'package:maternalcare/widgets/custom_button.dart';

class EditPasienScreen extends StatefulWidget {
  const EditPasienScreen({super.key});

  @override
  State<EditPasienScreen> createState() => _EditPasienScreenState();
}

class _EditPasienScreenState extends State<EditPasienScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _hpController;
  late TextEditingController _alamatController;
  late String _patientId;

  @override
  void initState() {
    super.initState();
    _patientId = (ModalRoute.of(context)?.settings.arguments as String?) ?? '';
    _namaController = TextEditingController();
    _hpController = TextEditingController();
    _alamatController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PatientProvider>();
      final patient = provider.patients.firstWhere((p) => p.id == _patientId, orElse: () => throw Exception('Patient not found'));
      _namaController.text = patient.namaLengkap ?? '';
      _hpController.text = patient.noHp ?? '';
      _alamatController.text = patient.alamat ?? '';
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hpController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _saveEdit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PatientProvider>();
    final index = provider.patients.indexWhere((p) => p.id == _patientId);
    if (index < 0) return;
    final original = provider.patients[index];
    final updated = Patient(
      id: original.id,
      nik: original.nik,
      namaLengkap: _namaController.text.trim(),
      jenisKelamin: original.jenisKelamin,
      tanggalLahir: original.tanggalLahir,
      noHp: _hpController.text.trim(),
      alamat: _alamatController.text.trim(),
      paritas: original.paritas,
      jumlahKehamilan: original.jumlahKehamilan,
      jumlahPersalinan: original.jumlahPersalinan,
      jumlahAnakHidup: original.jumlahAnakHidup,
      status: original.status,
    );
    final success = await provider.updatePatient(_patientId, updated);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data pasien berhasil diperbarui')));
      Navigator.of(context).pop(RouteConstants.pasienDetail);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.errorMessage ?? 'Gagal memperbarui')));
    }
  }

  Future<void> _deletePatient() async {
    final confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Hapus Pasien'),
      content: const Text('Yakin ingin menghapus data pasien ini? Tindakan ini tidak dapat dibatalkan.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
      ],
    ));
    if (confirm != true) return;
    final success = await context.read<PatientProvider>().deletePatient(_patientId);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pasien berhasil dihapus')));
      Navigator.of(context).popAndPushNamed(RouteConstants.pasienList);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Data Pasien')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CustomTextField(controller: _namaController, labelText: 'Nama Lengkap', prefixIcon: Icons.person, validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _hpController, labelText: 'No. HP', prefixIcon: Icons.phone, validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _alamatController, labelText: 'Alamat', prefixIcon: Icons.home, maxLines: 3),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(text: 'Simpan Perubahan', onPressed: _saveEdit),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _deletePatient,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Hapus Pasien', style: TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
