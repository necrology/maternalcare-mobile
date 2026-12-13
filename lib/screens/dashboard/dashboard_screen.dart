import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/models/patient_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// "Beranda" tab — 1:1 with android.html #tab-home.
///
/// Sections, in template order:
///   1. Patient quick banner (tap → Data Diri)
///   2. Dynamic clinical status card
///   3. Tanda Vital Terakhir grid (tap tile → normal-range snackbar)
///   4. Tren Tekanan Darah bars (tap bar → selected reading)
class DashboardScreen extends StatefulWidget {
  /// Tapping the patient banner switches the shell to the "Data Diri" tab —
  /// android.html `switchTab('profile')`.
  final VoidCallback? onOpenProfile;

  const DashboardScreen({super.key, this.onOpenProfile});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

/// One vital tile definition, matching the six cards in android.html.
class _VitalSpec {
  final String label;
  final String unit;
  final String normal;
  final IconData icon;
  final Color iconFg;
  final Color iconBg;
  final bool Function(Monitoring? m) warn;
  final String Function(Monitoring? m) value;

  const _VitalSpec({
    required this.label,
    required this.unit,
    required this.normal,
    required this.icon,
    required this.iconFg,
    required this.iconBg,
    required this.warn,
    required this.value,
  });
}

final List<_VitalSpec> _vitalSpecs = [
  _VitalSpec(
    label: 'Tekanan Darah',
    unit: 'mmHg',
    normal: 'Normal: 90/60 – 139/89 mmHg',
    icon: Icons.speed,
    iconFg: AppTheme.primaryColor,
    iconBg: AppTheme.primarySoft,
    warn: (m) {
      final s = m?.bpSystolic ?? 0;
      final d = m?.bpDiastolic ?? 0;
      return s >= 140 || d >= 90 || (s > 0 && s < 90);
    },
    value: (m) => m?.bpSystolic == null ? '-' : '${m!.bpSystolic}/${m.bpDiastolic}',
  ),
  _VitalSpec(
    label: 'DJJ (Janin)',
    unit: 'bpm',
    normal: 'Normal Janin: 110 – 160 bpm',
    icon: Icons.child_friendly,
    iconFg: const Color(0xFFE11D48),
    iconBg: const Color(0xFFFFF1F2),
    warn: (m) {
      final v = m?.djj ?? 0;
      return v > 0 && (v < 110 || v > 160);
    },
    value: (m) => m?.djj?.toString() ?? '-',
  ),
  _VitalSpec(
    label: 'Nadi Ibu',
    unit: 'bpm',
    normal: 'Normal Ibu: 60 – 100 bpm',
    icon: Icons.favorite,
    iconFg: const Color(0xFFDB2777),
    iconBg: const Color(0xFFFDF2F8),
    warn: (m) {
      final v = m?.heartRate ?? 0;
      return v > 0 && (v > 100 || v < 60);
    },
    value: (m) => m?.heartRate?.toString() ?? '-',
  ),
  _VitalSpec(
    label: 'Suhu Tubuh',
    unit: '°C',
    normal: 'Normal: 36.0 – 37.5 °C',
    icon: Icons.thermostat,
    iconFg: const Color(0xFFD97706),
    iconBg: const Color(0xFFFFFBEB),
    warn: (m) => (m?.temperature ?? 0) >= 37.6,
    value: (m) => m?.temperature?.toString() ?? '-',
  ),
  _VitalSpec(
    label: 'SpO2',
    unit: '%',
    normal: 'Normal: 96% – 100%',
    icon: Icons.air,
    iconFg: const Color(0xFF0284C7),
    iconBg: const Color(0xFFF0F9FF),
    warn: (m) {
      final v = m?.spo2 ?? 100;
      return v < 96;
    },
    value: (m) => m?.spo2?.toString() ?? '-',
  ),
  _VitalSpec(
    label: 'Laju Napas',
    unit: 'x/mnt',
    normal: 'Normal: 12 – 24 x/menit',
    icon: Icons.waves,
    iconFg: const Color(0xFF4F46E5),
    iconBg: const Color(0xFFEEF2FF),
    warn: (m) {
      final v = m?.respiratoryRate ?? 0;
      return v > 0 && (v > 24 || v < 12);
    },
    value: (m) => m?.respiratoryRate?.toString() ?? '-',
  ),
];

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _api = ApiService();
  Patient? _patient;
  List<Monitoring> _visits = [];
  bool _loading = true;
  String? _error;

  /// Bar selected in the mini BP chart (template: selectChartBar).
  Monitoring? _selectedBar;

  PatientProvider? _provider;

  @override
  void initState() {
    super.initState();
    // The shell keeps this tab alive inside an IndexedStack, so a connection
    // that recovers while the user is on another tab (Data Diri's "Coba Lagi",
    // for instance) would otherwise leave Beranda stuck on a stale error.
    _provider = context.read<PatientProvider>()..addListener(_onProviderChanged);
    _load();
  }

  @override
  void dispose() {
    _provider?.removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onProviderChanged() {
    // `_load` refetches through the provider, which notifies again, so bail
    // out while it runs to avoid re-entering it.
    if (!mounted || _loading) return;
    if (_patient == null && (_provider?.patients.isNotEmpty ?? false)) {
      _load();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final provider = context.read<PatientProvider>();
      // Always refetch: `/pasien` is scoped to the signed-in patient, and a
      // cached list from a previous account would point at the wrong id.
      await provider.fetchPatients();

      if (provider.patients.isEmpty) {
        if (!mounted) return;
        setState(() {
          // `fetchPatients` reports connection failures through the provider
          // instead of throwing, so surface them here rather than showing the
          // "not registered yet" message to a patient who is already linked.
          _error = provider.errorMessage;
          _loading = false;
          _patient = null;
          _visits = [];
        });
        return;
      }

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
        _selectedBar = null;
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

  void _showInfo(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xF20F172A),
          duration: const Duration(milliseconds: 2800),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppTheme.primaryColor,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(McSpace.lg, McSpace.lg, McSpace.lg, 96),
        children: [
          if (_error != null) ...[
            _errorBanner(_error!),
            const SizedBox(height: McSpace.md),
          ],
          if (_patient == null) ...[
            // Without a patient the banner is the whole story: rendering the
            // "not registered yet" card underneath would tell a linked patient
            // to contact a midwife over what is really a network error.
            if (_error == null) _emptyState(),
          ] else ...[
            _patientBanner(),
            const SizedBox(height: McSpace.lg),
            _statusCard(),
            const SizedBox(height: McSpace.lg),
            _vitalsSection(),
            if (_visits.length > 1) ...[
              const SizedBox(height: McSpace.lg),
              _trendCard(),
            ],
          ],
        ],
      ),
    );
  }

  // ---------- Sections ----------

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
          const Text('Belum ada data pasien',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          const Text(
            'Hubungi bidan atau tenaga kesehatan untuk mendaftarkan data kehamilan Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.muted, height: 1.4),
          ),
        ],
      ),
    );
  }

  /// Patient quick banner — android.html `.bg-white.p-3.5.rounded-2xl` row.
  Widget _patientBanner() {
    final p = _patient!;
    final age = p.birthDate != null && p.birthDate!.year > 1900
        ? DateTime.now().difference(p.birthDate!).inDays ~/ 365
        : null;

    return McCard(
      onTap: () {
        Feedback.forTap(context);
        widget.onOpenProfile?.call();
      },
      padding: const EdgeInsets.all(14),
      radius: 16,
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
          const SizedBox(width: McSpace.md),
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
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: age != null ? '$age thn · ' : '',
                        style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                      ),
                      const TextSpan(
                        text: 'Kehamilan ',
                        style: TextStyle(fontSize: 12, color: AppTheme.muted),
                      ),
                      TextSpan(
                        text: '${p.weeks} Minggu',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryHover),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: McSpace.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.primarySoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Profil',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
                SizedBox(width: 1),
                Icon(Icons.chevron_right, size: 14, color: AppTheme.primaryColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Dynamic clinical status card — colour follows the triage result.
  Widget _statusCard() {
    final latest = _latest;
    final triase = triaseOf(latest);
    final symptoms = latest?.symptomsList ?? const <String>[];
    // A patient with no visit yet has no clinical status — do not report
    // "normal", which would be a false reassurance.
    final hasData = latest != null;

    final (title, desc, icon) = !hasData
        ? (
            'BELUM ADA DATA',
            'Belum ada hasil pemeriksaan. Status kondisi akan tampil setelah bidan atau dokter melakukan kunjungan pertama.',
            Icons.monitor_heart_outlined,
          )
        : switch (triase) {
            Triase.merah => (
                'BAHAYA / DARURAT',
                'Terdeteksi tanda bahaya kehamilan (risiko preeklampsia berat/gawat janin). Segera hubungi Bidan atau ke IGD terdekat.',
                Icons.report_gmailerrorred_rounded,
              ),
            Triase.kuning => (
                'WASPADA (PANTAU)',
                'Ada parameter di luar rentang ideal. Istirahat cukup, ulangi pengukuran 1-2 jam lagi, dan konsultasikan dengan bidan.',
                Icons.warning_amber_rounded,
              ),
            Triase.hijau => (
                'NORMAL / STABIL',
                'Seluruh tanda-tanda vital ibu dan denyut jantung janin dalam batas normal. Pertahankan pola istirahat & nutrisi.',
                Icons.verified_user_rounded,
              ),
          };

    final bg = hasData ? triase.bg : AppTheme.borderSoft;
    final fg = hasData ? triase.fg : AppTheme.textSecondary;
    final borderColor = hasData ? triase.borderColor : AppTheme.border;
    final dot = hasData ? triase.dot : AppTheme.muted;

    return Container(
      padding: const EdgeInsets.all(McSpace.lg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: const [BoxShadow(color: Color(0x0F0F172A), blurRadius: 4, offset: Offset(0, 1))],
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
                        color: fg.withValues(alpha: .75),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(title,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg)),
                    const SizedBox(height: 6),
                    Text(
                      desc,
                      style: TextStyle(fontSize: 12, height: 1.45, color: fg.withValues(alpha: .9)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: McSpace.md),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: dot,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Color(0x1A0F172A), blurRadius: 3, offset: Offset(0, 1))],
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: McSpace.md),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: fg.withValues(alpha: .12)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Update: ${latest == null ? '-' : _fmtDate(latest.visitDate)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: fg.withValues(alpha: .8),
                    ),
                  ),
                ),
                Text(
                  !hasData
                      ? 'Belum ada kunjungan'
                      : symptoms.isEmpty
                          ? 'Tanpa keluhan'
                          : 'Keluhan: ${symptoms.length} item',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: fg.withValues(alpha: .85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "Tanda Vital Terakhir" grid — tap any card for its normal range.
  Widget _vitalsSection() {
    final m = _latest;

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
                  letterSpacing: .5,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                'Ketuk kartu untuk info normal',
                style: TextStyle(fontSize: 10, color: AppTheme.mutedLight, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: McSpace.sm),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.62,
          children: _vitalSpecs.map((spec) {
            final warn = spec.warn(m);
            return _VitalCard(
              spec: spec,
              value: spec.value(m),
              warn: warn,
              onTap: () {
                Feedback.forTap(context);
                _showInfo('${spec.label} • ${spec.normal}');
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Interactive mini BP trend — last six records (android.html #bpChartContainer).
  Widget _trendCard() {
    final recent = _visits.take(6).toList().reversed.toList();
    const maxVal = 180.0;

    return McCard(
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
                    const Text('Tren Tekanan Darah',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                    Text(
                      _selectedBar == null
                          ? 'Ketuk batang grafik untuk detail'
                          : '${_fmtDate(_selectedBar!.visitDate)}: '
                            '${_selectedBar!.bpSystolic}/${_selectedBar!.bpDiastolic} mmHg '
                            '(${triaseOf(_selectedBar).label})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: _selectedBar == null ? FontWeight.w400 : FontWeight.w700,
                        color: _selectedBar == null ? AppTheme.mutedLight : AppTheme.primaryHover,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _legend(const Color(0xFF14B8A6), 'Sis'),
                  const SizedBox(width: 8),
                  _legend(const Color(0xFF38BDF8), 'Dia'),
                ],
              ),
            ],
          ),
          const SizedBox(height: McSpace.md),
          SizedBox(
            height: 128,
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
                final selected = _selectedBar?.id == v.id;

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      Feedback.forTap(context);
                      setState(() => _selectedBar = v);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('$sys',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: selected ? AppTheme.primaryHover : AppTheme.muted,
                            )),
                        const SizedBox(height: 2),
                        SizedBox(
                          height: 88,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: 10,
                                height: 88 * sysF,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                  border: selected
                                      ? Border.all(color: AppTheme.primaryHover, width: 1)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Container(
                                width: 10,
                                height: 88 * diaF,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7DD3FC),
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                  border: selected
                                      ? Border.all(color: AppTheme.primaryHover, width: 1)
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${v.visitDate.day}/${v.visitDate.month}',
                          style: const TextStyle(fontSize: 9, color: AppTheme.mutedLight, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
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
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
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
            Expanded(child: Text(msg, style: const TextStyle(fontSize: 12, color: AppTheme.dangerColor))),
            TextButton(
              onPressed: _load,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.dangerColor,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('Coba lagi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  String _fmtDate(DateTime d) => formatDateId(d);
}

/// Interactive vital-sign tile — white card; abnormal values turn rose.
class _VitalCard extends StatelessWidget {
  final _VitalSpec spec;
  final String value;
  final bool warn;
  final VoidCallback onTap;

  const _VitalCard({
    required this.spec,
    required this.value,
    required this.warn,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: warn ? 0 : 1,
      shadowColor: const Color(0x140F172A),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: warn ? const Color(0xFFFDA4AF) : AppTheme.borderSoft,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      spec.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.muted),
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: warn ? AppTheme.dangerBg : spec.iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      spec.icon,
                      size: 14,
                      color: warn ? AppTheme.dangerColor : spec.iconFg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                        color: warn ? AppTheme.dangerColor : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(spec.unit, style: const TextStyle(fontSize: 10, color: AppTheme.mutedLight)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
