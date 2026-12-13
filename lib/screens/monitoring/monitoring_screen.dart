import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// "Riwayat" tab — 1:1 with android.html #tab-history.
///
/// Search field → status chips → history cards → detail bottom sheet.
class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _search = TextEditingController();

  List<Monitoring> _visits = [];
  bool _loading = true;
  String? _error;
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final provider = context.read<PatientProvider>();
      // Always refetch: the list is scoped to the signed-in patient.
      await provider.fetchPatients();

      final patient = provider.selectedPatient ??
          (provider.patients.isNotEmpty ? provider.patients.first : null);
      if (patient == null) {
        if (!mounted) return;
        setState(() {
          _visits = [];
          _loading = false;
        });
        return;
      }

      final res = await _api.get('/pasien/${patient.id}/monitoring');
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
        _visits = list;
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

  List<Monitoring> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return _visits.where((v) {
      final matchStatus = _filter == 'Semua' || triaseOf(v).label == _filter;
      final matchQuery = q.isEmpty ||
          _fmtDate(v.visitDate).toLowerCase().contains(q) ||
          v.notes.toLowerCase().contains(q) ||
          v.symptomsList.any((s) => s.toLowerCase().contains(q));
      return matchStatus && matchQuery;
    }).toList();
  }

  Future<void> _openDetail(Monitoring v) async {
    Feedback.forTap(context);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x801E293B),
      builder: (_) => _DetailSheet(record: v),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.primaryColor,
      onRefresh: _load,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(McSpace.lg, McSpace.lg, McSpace.lg, 96),
              children: [
                // Search
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: 'Cari tanggal, keluhan, atau catatan…',
                    hintStyle: const TextStyle(fontSize: 12, color: AppTheme.mutedLight),
                    prefixIcon: const Icon(Icons.search, size: 18, color: AppTheme.mutedLight),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: McSpace.md),

                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Normal', 'Waspada', 'Bahaya'].map((f) {
                      final active = _filter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () {
                            Feedback.forTap(context);
                            setState(() => _filter = f);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: active ? AppTheme.primaryColor : Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: active ? AppTheme.primaryColor : AppTheme.border,
                              ),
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

                // Count line
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Menampilkan ${_filtered.length} dari ${_visits.length} catatan',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.muted),
                      ),
                      const Text(
                        'Ketuk kartu untuk detail',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: McSpace.sm),

                if (_error != null) ...[
                  _errorNote(_error!),
                  const SizedBox(height: McSpace.md),
                ],

                if (_filtered.isEmpty)
                  McCard(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        const Icon(Icons.receipt_long_outlined, size: 40, color: AppTheme.mutedLight),
                        const SizedBox(height: McSpace.md),
                        Text(
                          _visits.isEmpty ? 'Belum ada riwayat' : 'Tidak ada riwayat yang cocok',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.muted),
                        ),
                      ],
                    ),
                  )
                else
                  ..._filtered.map((v) => Padding(
                        padding: const EdgeInsets.only(bottom: McSpace.md),
                        child: _HistoryCard(record: v, onTap: () => _openDetail(v)),
                      )),
              ],
            ),
    );
  }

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
}

// ---------------------------------------------------------------
// History card — android.html history list item
// ---------------------------------------------------------------
class _HistoryCard extends StatelessWidget {
  final Monitoring record;
  final VoidCallback onTap;

  const _HistoryCard({required this.record, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final triase = triaseOf(record);
    final symptoms = record.symptomsList;

    return McCard(
      onTap: onTap,
      padding: const EdgeInsets.all(McSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, size: 14, color: AppTheme.mutedLight),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${_fmtDate(record.visitDate)} • ${_fmtTime(record.visitDate)}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                ),
              ),
              TriaseBadge(triase: triase),
            ],
          ),
          const SizedBox(height: McSpace.md),
          Row(
            children: [
              _cell('TD (mmHg)', '${record.bpSystolic ?? '-'}/${record.bpDiastolic ?? '-'}'),
              const SizedBox(width: 8),
              _cell('DJJ (bpm)', '${record.djj ?? '-'}'),
              const SizedBox(width: 8),
              _cell('Nadi / Suhu',
                  '${record.heartRate ?? '-'} / ${record.temperature?.toString() ?? '-'}°'),
            ],
          ),
          if (symptoms.isNotEmpty) ...[
            const SizedBox(height: McSpace.sm),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: symptoms
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
          if (record.notes.isNotEmpty) ...[
            const SizedBox(height: McSpace.sm),
            Text(
              '"${record.notes}"',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppTheme.muted, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cell(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.mutedLight, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------
// Detail bottom sheet — android.html #detailModal
// ---------------------------------------------------------------
class _DetailSheet extends StatelessWidget {
  final Monitoring record;
  const _DetailSheet({required this.record});

  @override
  Widget build(BuildContext context) {
    final triase = triaseOf(record);
    final symptoms = record.symptomsList;
    final media = MediaQuery.of(context);
    // Sheet is drawn edge to edge over the system navigation bar; without the
    // inset added to the scroll content the last card is hidden by it.
    final bottomInset = media.padding.bottom;

    final config = switch (triase) {
      Triase.merah => ('BAHAYA / DARURAT', AppTheme.dangerBg, AppTheme.dangerBorder, AppTheme.dangerColor),
      Triase.kuning => ('WASPADA (PANTAU)', AppTheme.warnBg, AppTheme.warnBorder, AppTheme.warnColor),
      Triase.hijau => ('NORMAL / STABIL', AppTheme.okBg, AppTheme.okBorder, const Color(0xFF047857)),
    };

    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * .85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(McSpace.xl, 0, McSpace.lg, McSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Detail Pemeriksaan TTV',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                      Text(
                        '${_fmtDate(record.visitDate)} pukul ${_fmtTime(record.visitDate)} WIB',
                        style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFF1F5F9),
                    foregroundColor: AppTheme.muted,
                  ),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderSoft),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  McSpace.xl, McSpace.xl, McSpace.xl, McSpace.xl + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Result banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: config.$2,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: config.$3),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('HASIL EVALUASI',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: .5,
                                      color: config.$4.withValues(alpha: .75))),
                              const SizedBox(height: 1),
                              Text(config.$1,
                                  style: TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w800, color: config.$4)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .8),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            triase.label,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: config.$4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: McSpace.lg),

                  // Vitals grid
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _vit('Tekanan Darah', '${record.bpSystolic ?? '-'}/${record.bpDiastolic ?? '-'} mmHg'),
                      _vit('MAP', meanArterialPressure(record.bpSystolic, record.bpDiastolic) > 0
                          ? '${meanArterialPressure(record.bpSystolic, record.bpDiastolic).toStringAsFixed(0)} mmHg'
                          : '-'),
                      _vit('DJJ (Janin)', '${record.djj ?? '-'} bpm'),
                      _vit('Nadi Ibu', '${record.heartRate ?? '-'} bpm'),
                      _vit('Suhu Tubuh', '${record.temperature?.toString() ?? '-'} °C'),
                      _vit('SpO2', '${record.spo2 ?? '-'} %'),
                      _vit('Laju Napas', '${record.respiratoryRate ?? '-'} x/mnt'),
                      if (record.hbLevel != null) _vit('Hb', '${record.hbLevel} g/dL'),
                    ],
                  ),
                  const SizedBox(height: McSpace.lg),

                  // Symptoms
                  const Text('Keluhan Penyerta',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                  const SizedBox(height: 6),
                  if (symptoms.isEmpty)
                    const Text('Tidak ada keluhan yang dicatat.',
                        style: TextStyle(fontSize: 12, color: AppTheme.mutedLight))
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: symptoms
                          .map((s) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppTheme.dangerBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.dangerBorder),
                                ),
                                child: Text(s,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFBE123C))),
                              ))
                          .toList(),
                    ),
                  const SizedBox(height: McSpace.lg),

                  // Notes
                  const Text('Catatan Pemeriksaan',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      record.notes.isEmpty ? '-' : record.notes,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: McSpace.lg),

                  // Normal ranges reference
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primaryBorder),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rentang Normal Kehamilan',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryHover)),
                        SizedBox(height: 4),
                        Text(
                          'TD 90/60–139/89 · MAP 65–105 · DJJ 110–160 bpm · Nadi 60–100 bpm · '
                          'Suhu 36.0–37.5°C · SpO2 ≥96% · RR 12–24 · Hb ≥11 g/dL',
                          style: TextStyle(fontSize: 10, height: 1.5, color: Color(0xFF115E59)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: McSpace.sm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _vit(String label, String value) => SizedBox(
        width: 150,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.mutedLight)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
            ],
          ),
        ),
      );
}

String _fmtDate(DateTime d) =>
    '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'][d.month - 1]} ${d.year}';

String _fmtTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
