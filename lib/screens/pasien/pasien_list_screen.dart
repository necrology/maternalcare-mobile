import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/patient_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// Pasien list — searchable, mirrors monitoring.html toolbar.
class PasienListScreen extends StatefulWidget {
  const PasienListScreen({super.key});

  @override
  State<PasienListScreen> createState() => _PasienListScreenState();
}

class _PasienListScreenState extends State<PasienListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<PatientProvider>();
      if (p.patients.isEmpty) p.fetchPatients();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        title: const Text(
          'Data Pasien',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, RouteConstants.tambahPasien),
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryColor),
            tooltip: 'Tambah pasien',
          ),
        ],
      ),
      body: Consumer<PatientProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.patients.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
          }

          final list = provider.patients.where((p) {
            final q = _query.trim().toLowerCase();
            if (q.isEmpty) return true;
            return p.fullName.toLowerCase().contains(q) ||
                p.nik.contains(q) ||
                (p.phone ?? '').contains(q);
          }).toList();

          return RefreshIndicator(
            onRefresh: provider.fetchPatients,
            color: AppTheme.primaryColor,
            child: ListView(
              padding: McSpace.page,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'Cari nama, NIK, atau telepon…',
                      hintStyle: TextStyle(fontSize: 13, color: AppTheme.mutedLight),
                      prefixIcon: Icon(Icons.search, size: 20, color: AppTheme.mutedLight),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: McSpace.md),

                if (provider.errorMessage != null) ...[
                  _errorNote(provider.errorMessage!),
                  const SizedBox(height: McSpace.md),
                ],

                Text(
                  '${list.length} pasien',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.muted),
                ),
                const SizedBox(height: 8),

                if (list.isEmpty)
                  _empty()
                else
                  ...list.map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _patientCard(p),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _patientCard(Patient p) {
    final tri = p.trimesterValue;
    return McCard(
      onTap: () {
        context.read<PatientProvider>().selectPatient(p.id.toString());
        Navigator.pushNamed(context, RouteConstants.pasienDetail, arguments: p.id.toString());
      },
      borderColor: p.highRisk ? AppTheme.dangerBorder : AppTheme.borderSoft,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.highRisk ? AppTheme.dangerBg : AppTheme.primarySoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.highRisk ? AppTheme.dangerBorder : AppTheme.primaryBorder),
                ),
                alignment: Alignment.center,
                child: Text(
                  initialsOf(p.fullName),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: p.highRisk ? AppTheme.dangerColor : AppTheme.primaryHover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p.nik} · ${p.weeks} mgg',
                      style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                    ),
                  ],
                ),
              ),
              if (p.highRisk)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.dangerBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppTheme.dangerBorder),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 11, color: AppTheme.dangerColor),
                      SizedBox(width: 3),
                      Text('Risiko', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppTheme.dangerColor)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: McSpace.md),
          Row(
            children: [
              _stat('Usia Hamil', '${p.weeks}', 'mgg'),
              const SizedBox(width: 8),
              _stat('Trimester', '$tri', ''),
              const SizedBox(width: 8),
              _stat('Gol. Darah', p.bloodType ?? '-', ''),
            ],
          ),
          const SizedBox(height: McSpace.md),
          Divider(height: 1, color: AppTheme.borderSoft),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.event, size: 13, color: AppTheme.mutedLight),
              const SizedBox(width: 4),
              Expanded(
                child: Text('HPL ${p.hplLabel}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
              ),
              const Text('Detail →',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, String unit) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppTheme.mutedLight)),
              const SizedBox(height: 2),
              Text(
                unit.isEmpty ? value : '$value $unit',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      );

  Widget _empty() => McCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.people_outline, size: 46, color: AppTheme.mutedLight),
            const SizedBox(height: McSpace.md),
            Text(
              _query.isEmpty ? 'Belum ada pasien' : 'Pasien tidak ditemukan',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              _query.isEmpty
                  ? 'Tambahkan pasien untuk mulai memantau.'
                  : 'Tidak ada hasil untuk "$_query".',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
            const SizedBox(height: McSpace.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              onPressed: () => Navigator.pushNamed(context, RouteConstants.tambahPasien),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Tambah Pasien', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  Widget _errorNote(String msg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.dangerBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.dangerBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, size: 16, color: AppTheme.dangerColor),
            const SizedBox(width: 8),
            Expanded(child: Text(msg, style: const TextStyle(fontSize: 12, color: AppTheme.dangerColor))),
          ],
        ),
      );
}
