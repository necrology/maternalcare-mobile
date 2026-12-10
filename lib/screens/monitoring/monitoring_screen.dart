import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// "Riwayat" tab — aggregated visit timeline with triage filters.
class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final ApiService _api = ApiService();
  List<_Visit> _visits = [];
  bool _loading = true;
  String? _error;
  String _filter = 'Semua';
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final provider = context.read<PatientProvider>();
      if (provider.patients.isEmpty) await provider.fetchPatients();

      final all = <_Visit>[];
      for (final p in provider.patients) {
        final res = await _api.get('/pasien/${p.id}/monitoring');
        if (res.data is Map && (res.data as Map)['data'] is List) {
          for (final e in ((res.data as Map)['data'] as List)) {
            if (e is Map<String, dynamic>) {
              all.add(_Visit(Monitoring.fromJson(e), p.fullName));
            }
          }
        }
      }
      all.sort((a, b) => b.monitoring.visitDate.compareTo(a.monitoring.visitDate));
      if (!mounted) return;
      setState(() {
        _visits = all;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak dapat memuat riwayat';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'Semua'
        ? _visits
        : _visits.where((v) => triaseOf(v.monitoring).label == _filter).toList();

    final counts = {
      'Merah': _visits.where((v) => triaseOf(v.monitoring) == Triase.merah).length,
      'Kuning': _visits.where((v) => triaseOf(v.monitoring) == Triase.kuning).length,
      'Hijau': _visits.where((v) => triaseOf(v.monitoring) == Triase.hijau).length,
    };

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        title: const Text(
          'Riwayat Kunjungan',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
        ),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh, color: AppTheme.muted)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppTheme.primaryColor,
              child: ListView(
                padding: McSpace.page,
                children: [
                  // KPI row
                  Row(
                    children: [
                      _kpi('Total', _visits.length, AppTheme.textSecondary, AppTheme.bg),
                      const SizedBox(width: 8),
                      _kpi('Merah', counts['Merah']!, AppTheme.dangerColor, AppTheme.dangerBg),
                      const SizedBox(width: 8),
                      _kpi('Kuning', counts['Kuning']!, AppTheme.warnColor, AppTheme.warnBg),
                      const SizedBox(width: 8),
                      _kpi('Hijau', counts['Hijau']!, const Color(0xFF047857), AppTheme.okBg),
                    ],
                  ),
                  const SizedBox(height: McSpace.md),

                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Semua', 'Merah', 'Kuning', 'Hijau'].map((f) {
                        final active = _filter == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () => setState(() => _filter = f),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: active ? AppTheme.primaryColor : Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: active ? AppTheme.primaryColor : AppTheme.border),
                              ),
                              child: Text(
                                f,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: active ? Colors.white : AppTheme.muted,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: McSpace.md),

                  if (_error != null) ...[
                    _errorNote(_error!),
                    const SizedBox(height: McSpace.md),
                  ],

                  if (filtered.isEmpty)
                    McCard(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          const Icon(Icons.assignment_outlined, size: 44, color: AppTheme.mutedLight),
                          const SizedBox(height: McSpace.md),
                          Text(
                            _visits.isEmpty ? 'Belum ada kunjungan' : 'Tidak ada data $_filter',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          const Text('Catat kunjungan dari tab pasien.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                        ],
                      ),
                    )
                  else
                    ...filtered.map((v) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _visitCard(v),
                        )),
                ],
              ),
            ),
    );
  }

  Widget _visitCard(_Visit v) {
    final m = v.monitoring;
    final t = triaseOf(m);
    final symptoms = m.symptomsList;

    return McCard(
      onTap: () => Navigator.pushNamed(
        context,
        RouteConstants.pasienDetail,
        arguments: m.patientId.toString(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  v.patientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                ),
              ),
              TriaseBadge(triase: t),
            ],
          ),
          const SizedBox(height: 3),
          Text('${_fmtDate(m.visitDate)} · UK ${m.gestationalWeek} mgg',
              style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
          const SizedBox(height: McSpace.md),
          Row(
            children: [
              _cell('TD (mmHg)', '${m.bpSystolic ?? '-'}/${m.bpDiastolic ?? '-'}'),
              const SizedBox(width: 8),
              _cell('DJJ (bpm)', '${m.djj ?? '-'}'),
              const SizedBox(width: 8),
              _cell('Nadi / Suhu', '${m.heartRate ?? '-'} / ${m.temperature?.toString() ?? '-'}°'),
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
        ],
      ),
    );
  }

  Widget _kpi(String label, int value, Color fg, Color bg) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Text('$value', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: fg)),
              Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: fg.withValues(alpha: .8))),
            ],
          ),
        ),
      );

  Widget _cell(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(color: AppTheme.bg, borderRadius: BorderRadius.circular(9)),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.mutedLight)),
              const SizedBox(height: 1),
              Text(value,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
            ],
          ),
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

class _Visit {
  final Monitoring monitoring;
  final String patientName;
  _Visit(this.monitoring, this.patientName);
}

String _fmtDate(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}
