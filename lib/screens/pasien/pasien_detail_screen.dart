import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';

class PasienDetailScreen extends StatefulWidget {
  const PasienDetailScreen({super.key});

  @override
  State<PasienDetailScreen> createState() => _PasienDetailScreenState();
}

class _PasienDetailScreenState extends State<PasienDetailScreen> {
  String? _patientId;

  @override
  void initState() {
    super.initState();
    _patientId = ModalRoute.of(context)?.settings.arguments as String?;
    if (_patientId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<PatientProvider>().loadDetail(_patientId!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pasien')),
      body: Consumer<PatientProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedPatient == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final patient = provider.selectedPatient;
          if (patient == null) {
            return const Center(child: Text('Tidak ada data pasien'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          child: Icon(Icons.person, size: 40, color: Theme.of(context).colorScheme.primary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(patient.namaLengkap, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('NIK: ${patient.nik}', style: TextStyle(color: Colors.grey.shade700)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Biodata pribadi
                _sectionTitle('Data Pribadi'),
                Card(
                  child: Column(
                    children: [
                      _infoRow('Jenis Kelamin', 'Perempuan'),
                      _infoRow(
                        'Tanggal Lahir',
                        patient.tanggalLahir != null ? DateFormat('dd MMM yyyy').format(patient.tanggalLahir!) : '-',
                      ),
                      _infoRow('Agama', patient.agama ?? '-'),
                      _infoRow('Pendidikan', patient.pendidikan ?? '-'),
                      _infoRow('Pekerjaan', patient.pekerjaan ?? '-'),
                      _infoRow('Golongan Darah', patient.golonganDarrah ?? '-'),
                      _infoRow('No. HP', patient.noHp ?? '-'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Data obstetri & keluarga
                _sectionTitle('Obstetri & Keluarga'),
                Card(
                  child: Column(
                    children: [
                      _infoRow('Alamat', patient.alamat ?? '-'),
                      _infoRow(
                        'Kelurahan/Kecamatan/Kabupaten',
                        '${patient.kelurahan ?? '-'}, ${(patient.kecamatan ?? '-')}, ${(patient.kabupaten ?? '-')}',
                      ),
                      _infoRow('Status Pernikahan', patient.maritalStatus ?? '-'),
                      _infoRow('Nama Pasangan', patient.spouseName ?? '-'),
                      _infoRow('HPHT', patient.hpht ?? '-'),
                      _infoRow('HPL', patient.hpl ?? '-'),
                      _infoRow('Paritas', patient.paritas != null ? 'P${patient.paritas}' : '-'),
                      _infoRow('Jumlah Kehamilan', patient.jumlahKehamilan?.toString() ?? '-'),
                      _infoRow('Jumlah Persalinan', patient.jumlahPersalinan?.toString() ?? '-'),
                      _infoRow('Jumlah Anak Hidup', patient.jumlahAnakHidup?.toString() ?? '-'),
                      _infoRow('Riwayat Abortus', patient.riwayatAbortus ?? '-'),
                      _infoRow('Tinggi Fundus', patient.tinggiFundus != null ? '${patient.tinggiFundus} cm' : '-'),
                      _infoRow('Status', patient.status ?? '-'),
                      _infoRow('Trimester', patient.trimester),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(
                          context, RouteConstants.editPasien,
                          arguments: patient.id,
                        ),
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Data'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.medical_services_outlined),
                        label: const Text('Monitoring ANC'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: TextStyle(color: Colors.grey.shade700))),
          const Text(': '),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
