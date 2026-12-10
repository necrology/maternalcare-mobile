import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/models/patient_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// Patient detail — 3-tab view mirroring android.html.
class PasienDetailScreen extends StatefulWidget {
  const PasienDetailScreen({super.key});

  @override
  State<PasienDetailScreen> createState() => _PasienDetailScreenState();
}

class _PasienDetailScreenState extends State<PasienDetailScreen> {
  final ApiService _api = ApiService();
  Patient? _patient;
  List<Monitoring> _visits = [];
  bool _loading = true;
  String? _error;
  int _tab = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final id = ModalRoute.of(context)?.settings.arguments?.toString();
    if (id == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _api.get('/pasien/$id');
      final m = await _api.get('/pasien/$id/monitoring');

      final patientData = p.data is Map && (p.data as Map)['data'] is Map
          ? (p.data as Map)['data'] as Map<String, dynamic>
          : <String, dynamic>{};

      final list = <Monitoring>[];
      if (m.data is Map && (m.data as Map)['data'] is List) {
        for (final e in ((m.data as Map)['data'] as List)) {
          if (e is Map<String, dynamic>) list.add(Monitoring.fromJson(e));
        }
      }
      list.sort((a, b) => b.visitDate.compareTo(a.visitDate));

      if (!mounted) return;
      setState(() {
        _patient = Patient.fromJson(patientData);
        _visits = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak dapat memuat detail pasien';
        _loading = false;
      });
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Pasien', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: const Text(
          'Yakin ingin menghapus data pasien ini? Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final done = await context.read<PatientProvider>().deletePatient(_patient!.id.toString());
    if (!mounted) return;
    if (done) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pasien dihapus'), backgroundColor: AppTheme.okColor),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        title: Text(
          _patient?.fullName ?? 'Detail Pasien',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
        ),
        actions: [
          if (_patient != null)
            IconButton(
              onPressed: () => Navigator.pushNamed(context, RouteConstants.tambahPasien, arguments: _patient)
                  .then((_) => _load()),
              icon: const Icon(Icons.edit_outlined, size: 20, color: AppTheme.muted),
              tooltip: 'Ubah data',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: AppTheme.dangerColor)))
              : _patient == null
                  ? const SizedBox()
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppTheme.primaryColor,
                      child: ListView(
                        padding: McSpace.page,
                        children: [
                          _header(),
                          const SizedBox(height: McSpace.lg),
                          _tabs(),
                          const SizedBox(height: McSpace.lg),
                          if (_tab == 0) _beranda(),
                          if (_tab == 1) _riwayat(),
                          if (_tab == 2) _profil(),
                        ],
                      ),
                    ),
    );
  }

  Widget _header() {
    final p = _patient!;
    return McCard(
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryBorder),
            ),
            alignment: Alignment.center,
            child: Text(
              initialsOf(p.fullName),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primaryHover),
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
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 2),
                Text('NIK ${p.nik}', style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
                const SizedBox(height: 4),
                Text(
                  'G${p.gravida}P${p.para} · ${p.weeks} minggu · ${trimesterLabel(p.weeks)}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    const labels = ['Beranda', 'Riwayat', 'Profil'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == _tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: active ? AppTheme.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active ? AppTheme.primaryHover : AppTheme.muted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _beranda() {
    final latest = _visits.isEmpty ? null : _visits.first;
    final triase = triaseOf(latest);
    final symptoms = latest?.symptomsList ?? const <String>[];

    final (title, desc) = switch (triase) {
      Triase.merah => ('BAHAYA / DARURAT', 'Segera hubungi Bidan atau ke IGD terdekat.'),
      Triase.kuning => ('WASPADA (PANTAU)', 'Ulangi pengukuran & konsultasi dengan bidan.'),
      Triase.hijau => ('NORMAL / STABIL', 'Tanda vital dalam batas normal.'),
    };

    final sys = latest?.bpSystolic ?? 0;
    final dia = latest?.bpDiastolic ?? 0;
    final djj = latest?.djj ?? 0;
    final hr = latest?.heartRate ?? 0;
    final temp = latest?.temperature ?? 0;
    final spo2 = latest?.spo2 ?? 0;
    final rr = latest?.respiratoryRate ?? 0;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: triase.bg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: triase.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: triase.fg)),
              const SizedBox(height: 4),
              Text(desc, style: TextStyle(fontSize: 12, height: 1.4, color: triase.fg.withValues(alpha: .9))),
              const SizedBox(height: McSpace.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Update: ${latest == null ? '-' : _fmtDate(latest.visitDate)}',
                      style: TextStyle(fontSize: 11, color: triase.fg.withValues(alpha: .8)),
                    ),
                  ),
                  Text(
                    symptoms.isEmpty ? 'Tanpa keluhan' : 'Keluhan: ${symptoms.length}',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: triase.fg),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: McSpace.lg),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'TANDA VITAL TERAKHIR',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: .4,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            VitalTile(
              label: 'Tekanan Darah',
              value: latest == null ? '-' : '$sys/$dia',
              unit: 'mmHg',
              icon: Icons.speed,
              warn: sys >= 140 || (sys > 0 && sys < 90),
            ),
            VitalTile(
              label: 'DJJ (Janin)',
              value: latest?.djj?.toString() ?? '-',
              unit: 'bpm',
              icon: Icons.child_friendly,
              warn: djj > 0 && (djj < 110 || djj > 160),
            ),
            VitalTile(
              label: 'Nadi Ibu',
              value: latest?.heartRate?.toString() ?? '-',
              unit: 'bpm',
              icon: Icons.monitor_heart,
              warn: hr > 0 && (hr > 100 || hr < 60),
            ),
            VitalTile(
              label: 'Suhu Tubuh',
              value: latest?.temperature?.toString() ?? '-',
              unit: '°C',
              icon: Icons.thermostat,
              warn: temp >= 37.6,
            ),
            VitalTile(
              label: 'SpO₂',
              value: latest?.spo2?.toString() ?? '-',
              unit: '%',
              icon: Icons.air,
              warn: spo2 > 0 && spo2 < 96,
            ),
            VitalTile(
              label: 'Laju Napas',
              value: latest?.respiratoryRate?.toString() ?? '-',
              unit: 'x/mnt',
              icon: Icons.waves,
              warn: rr > 0 && (rr > 24 || rr < 12),
            ),
          ],
        ),
        const SizedBox(height: McSpace.lg),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pushNamed(
                  context,
                  RouteConstants.tambahMonitoring,
                  arguments: _patient!.id.toString(),
                ).then((_) => _load()),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Input TTV', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(52, 46),
                side: const BorderSide(color: AppTheme.dangerBorder),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _delete,
              child: const Icon(Icons.delete_outline, size: 18, color: AppTheme.dangerColor),
            ),
          ],
        ),
      ],
    );
  }

  Widget _riwayat() {
    if (_visits.isEmpty) {
      return McCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.assignment_outlined, size: 44, color: AppTheme.mutedLight),
            const SizedBox(height: McSpace.md),
            const Text('Belum ada riwayat',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            const Text('Tambahkan kunjungan ANC pertama.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.muted)),
            const SizedBox(height: McSpace.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              onPressed: () => Navigator.pushNamed(
                context,
                RouteConstants.tambahMonitoring,
                arguments: _patient!.id.toString(),
              ).then((_) => _load()),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Input TTV', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${_visits.length} kunjungan tercatat',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.muted)),
        const SizedBox(height: 8),
        ..._visits.map((v) {
          final t = triaseOf(v);
          final symptoms = v.symptomsList;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: McCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14, color: AppTheme.mutedLight),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${_fmtDate(v.visitDate)} · UK ${v.gestationalWeek} mgg',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                        ),
                      ),
                      TriaseBadge(triase: t),
                    ],
                  ),
                  const SizedBox(height: McSpace.md),
                  Row(
                    children: [
                      _cell('TD (mmHg)', '${v.bpSystolic ?? '-'}/${v.bpDiastolic ?? '-'}'),
                      const SizedBox(width: 8),
                      _cell('DJJ (bpm)', '${v.djj ?? '-'}'),
                      const SizedBox(width: 8),
                      _cell('Nadi / Suhu', '${v.heartRate ?? '-'} / ${v.temperature?.toString() ?? '-'}°'),
                    ],
                  ),
                  if (symptoms.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: symptoms
                          .map((s) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppTheme.dangerBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppTheme.dangerBorder),
                                ),
                                child: Text(s,
                                    style: const TextStyle(
                                        fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.dangerColor)),
                              ))
                          .toList(),
                    ),
                  ],
                  if (v.notes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('"${v.notes}"',
                        style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppTheme.muted)),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _cell(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: AppTheme.bg, borderRadius: BorderRadius.circular(10)),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.mutedLight)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
            ],
          ),
        ),
      );

  Widget _profil() {
    final p = _patient!;
    final progress = (p.weeks / 40).clamp(0.0, 1.0);

    return Column(
      children: [
        McCard(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF14B8A6), Color(0xFF059669)]),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  initialsOf(p.fullName),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              const SizedBox(height: McSpace.md),
              Text(p.fullName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
              const SizedBox(height: 2),
              Text('Kehamilan G${p.gravida}P${p.para} · Gol. Darah ${p.bloodType ?? '-'}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
              const SizedBox(height: McSpace.lg),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.primaryBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Progres Kehamilan',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryHover)),
                        ),
                        Text('${p.weeks} / 40 minggu',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.primaryHover)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: AppTheme.primaryBorder,
                        valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(trimesterLabel(p.weeks),
                              style: const TextStyle(fontSize: 10, color: AppTheme.primaryHover)),
                        ),
                        Text('HPL ${p.hplLabel}',
                            style: const TextStyle(
                                fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.primaryHover)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: McSpace.md),
        McCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _infoRow(Icons.person_outline, 'Nama Lengkap', p.fullName),
              _divider(),
              _infoRow(Icons.event_outlined, 'Tanggal Lahir', p.birthDate == null ? '-' : _fmtDate(p.birthDate!)),
              _divider(),
              _infoRow(Icons.home_outlined, 'Alamat', p.address ?? '-'),
              _divider(),
              _infoRow(Icons.call_outlined, 'Kontak Darurat',
                  '${p.emergencyContact ?? '-'}${(p.emergencyPhone ?? '').isEmpty ? '' : ' · ${p.emergencyPhone}'}'),
              _divider(),
              _infoRow(Icons.water_drop_outlined, 'Gol. Darah', p.bloodType ?? '-'),
              _divider(),
              _infoRow(Icons.pregnant_woman, 'HPHT', p.lmpDate == null ? '-' : _fmtDate(p.lmpDate!)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: AppTheme.bg, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 16, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.mutedLight)),
                  const SizedBox(height: 1),
                  Text(value,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _divider() => Divider(height: 1, color: AppTheme.borderSoft, indent: 14, endIndent: 14);

  String _fmtDate(DateTime d) {
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}
