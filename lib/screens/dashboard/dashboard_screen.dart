import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/models/patient_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// "Beranda" tab — mirrors android.html #tab-home.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _api = ApiService();
  Patient? _patient;
  List<Monitoring> _visits = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final provider = context.read<PatientProvider>();
      if (provider.patients.isEmpty) await provider.fetchPatients();

      if (provider.patients.isEmpty) {
        setState(() {
          _loading = false;
          _patient = null;
          _visits = [];
        });
        return;
      }

      // Prefer the selected patient, else the first one.
      final target = provider.selectedPatient ?? provider.patients.first;
      final res = await _api.get('/pasien/${target.id}/monitoring');
      final list = <Monitoring>[];
      final data = res.data;
      if (data is Map && data['data'] is List) {
        for (final e in (data['data'] as List)) {
          if (e is Map<String, dynamic>) list.add(Monitoring.fromJson(e));
        }
      }
      list.sort((a, b) => b.visitDate.compareTo(a.visitDate));

      if (!mounted) return;
      setState(() {
        _patient = target;
        _visits = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak dapat memuat data';
        _loading = false;
      });
    }
  }

  Monitoring? get _latest => _visits.isEmpty ? null : _visits.first;

  @override
  Widget build(BuildContext context) {
    final latest = _latest;
    final triase = triaseOf(latest);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: AppTheme.primaryColor,
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
              : ListView(
                  padding: McSpace.page,
                  children: [
                    _topBar(),
                    const SizedBox(height: McSpace.xl),
                    if (_patient == null)
                      _emptyState()
                    else ...[
                      _patientBanner(),
                      const SizedBox(height: McSpace.md),
                      _statusCard(triase),
                      const SizedBox(height: McSpace.xl),
                      _vitalsSection(latest),
                      if (_visits.length > 1) ...[
                        const SizedBox(height: McSpace.xl),
                        _trendCard(),
                      ],
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: McSpace.md),
                      _errorBanner(_error!),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  // ---------- Sections ----------

  Widget _topBar() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.monitor_heart, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MaternalCare',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
              ),
              Text(
                'Beranda Monitoring',
                style: TextStyle(fontSize: 11, color: AppTheme.muted, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _load,
          icon: const Icon(Icons.refresh, color: AppTheme.muted),
          tooltip: 'Muat ulang',
        ),
      ],
    );
  }

  Widget _emptyState() {
    return McCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.person_add_alt_1, color: AppTheme.primaryColor, size: 26),
          ),
          const SizedBox(height: McSpace.lg),
          const Text(
            'Belum ada pasien',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tambahkan pasien di tab Pasien untuk mulai memantau tanda vital.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.muted, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _patientBanner() {
    final p = _patient!;
    return McCard(
      onTap: () => Provider.of<PatientProvider>(context, listen: false).selectPatient(p.id.toString()),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryBorder),
            ),
            alignment: Alignment.center,
            child: Text(
              initialsOf(p.fullName),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryHover,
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
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Kehamilan ${p.weeks} minggu · G${p.gravida}P${p.para}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Profil', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
                SizedBox(width: 2),
                Icon(Icons.chevron_right, size: 14, color: AppTheme.primaryColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard(Triase triase) {
    final (title, desc, icon) = switch (triase) {
      Triase.merah => (
          'BAHAYA / DARURAT',
          'Terdeteksi tanda bahaya kehamilan. Segera hubungi Bidan atau ke IGD terdekat.',
          Icons.report_gmailerrorred_rounded,
        ),
      Triase.kuning => (
          'WASPADA (PANTAU)',
          'Ada parameter di luar rentang ideal. Istirahat cukup dan ulangi pengukuran 1–2 jam lagi.',
          Icons.warning_amber_rounded,
        ),
      Triase.hijau => (
          'NORMAL / STABIL',
          'Seluruh tanda vital ibu dan denyut jantung janin dalam batas normal.',
          Icons.verified_user_rounded,
        ),
    };

    final latest = _latest;
    final symptoms = latest?.symptomsList ?? const <String>[];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: triase.bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: triase.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STATUS KONDISI TERKINI',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .6,
                        color: triase.fg.withValues(alpha: .75),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: triase.fg),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      desc,
                      style: TextStyle(fontSize: 12, height: 1.45, color: triase.fg.withValues(alpha: .9)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: triase.dot,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: McSpace.md),
          Divider(color: triase.fg.withValues(alpha: .12), height: 1),
          const SizedBox(height: 8),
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
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: triase.fg.withValues(alpha: .9)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vitalsSection(Monitoring? m) {
    final sys = m?.bpSystolic ?? 0;
    final dia = m?.bpDiastolic ?? 0;
    final djj = m?.djj ?? 0;
    final hr = m?.heartRate ?? 0;
    final temp = m?.temperature ?? 0;
    final spo2 = m?.spo2 ?? 0;
    final rr = m?.respiratoryRate ?? 0;

    final tiles = [
      VitalTile(
        label: 'Tekanan Darah',
        value: m == null ? '-' : '$sys/$dia',
        unit: 'mmHg',
        icon: Icons.speed,
        warn: sys >= 140 || (sys > 0 && sys < 90),
      ),
      VitalTile(
        label: 'DJJ (Janin)',
        value: m?.djj?.toString() ?? '-',
        unit: 'bpm',
        icon: Icons.child_friendly,
        warn: djj > 0 && (djj < 110 || djj > 160),
      ),
      VitalTile(
        label: 'Nadi Ibu',
        value: m?.heartRate?.toString() ?? '-',
        unit: 'bpm',
        icon: Icons.favorite,
        warn: hr > 0 && (hr > 100 || hr < 60),
      ),
      VitalTile(
        label: 'Suhu Tubuh',
        value: m?.temperature?.toString() ?? '-',
        unit: '°C',
        icon: Icons.thermostat,
        warn: temp >= 37.6,
      ),
      VitalTile(
        label: 'SpO₂',
        value: m?.spo2?.toString() ?? '-',
        unit: '%',
        icon: Icons.air,
        warn: spo2 > 0 && spo2 < 96,
      ),
      VitalTile(
        label: 'Laju Napas',
        value: m?.respiratoryRate?.toString() ?? '-',
        unit: 'x/mnt',
        icon: Icons.waves,
        warn: rr > 0 && (rr > 24 || rr < 12),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'TANDA VITAL TERAKHIR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .4,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text('Kunjungan terbaru', style: TextStyle(fontSize: 10, color: AppTheme.mutedLight)),
            ],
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
          children: tiles,
        ),
      ],
    );
  }

  /// Mini blood-pressure trend using the last six readings.
  Widget _trendCard() {
    final recent = _visits.take(6).toList().reversed.toList();
    const maxVal = 180.0;

    return McCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tren Tekanan Darah',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                    Text('6 kunjungan terakhir',
                        style: TextStyle(fontSize: 11, color: AppTheme.mutedLight)),
                  ],
                ),
              ),
              Row(
                children: [
                  _legend(AppTheme.primaryColor, 'Sis'),
                  const SizedBox(width: 8),
                  _legend(const Color(0xFF38BDF8), 'Dia'),
                ],
              ),
            ],
          ),
          const SizedBox(height: McSpace.md),
          SizedBox(
            height: 110,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: recent.map((v) {
                final sys = v.bpSystolic ?? 0;
                final dia = v.bpDiastolic ?? 0;
                final sysF = (sys / maxVal).clamp(0.05, 1.0);
                final diaF = (dia / maxVal).clamp(0.05, 1.0);
                final color = sys >= 160
                    ? const Color(0xFFF43F5E)
                    : sys >= 140
                        ? const Color(0xFFF59E0B)
                        : AppTheme.primaryColor;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('$sys',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.muted)),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: 72,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(width: 9, height: 72 * sysF,
                                decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(4)))),
                            const SizedBox(width: 2),
                            Container(width: 9, height: 72 * diaF,
                                decoration: const BoxDecoration(color: Color(0xFF7DD3FC), borderRadius: BorderRadius.vertical(top: Radius.circular(4)))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text('${v.visitDate.day}/${v.visitDate.month}',
                          style: const TextStyle(fontSize: 9, color: AppTheme.mutedLight)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color c, String label) => Row(children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.muted)),
      ]);

  Widget _errorBanner(String msg) => Container(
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
            Expanded(
              child: Text(msg, style: const TextStyle(fontSize: 12, color: AppTheme.dangerColor)),
            ),
          ],
        ),
      );

  String _fmtDate(DateTime d) => '${d.day} ${const ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'][d.month - 1]} ${d.year}';
}
