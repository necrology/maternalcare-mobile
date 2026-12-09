import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:maternalcare/models/monitoring_model.dart' show MonitoringRecord;
import 'package:maternalcare/routes/app_routes.dart';

/// Detail view for a single ANC monitoring record
class MonitoringDetailScreen extends StatelessWidget {
  const MonitoringDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final visit = args.isEmpty
        ? {
            'bulanKe': 3,
            'bp': '112/72',
            'bb': 53.5,
            'fhr': 145,
            'tfu': 15,
            'imunisasiTT': 'Ke-1',
            'tabletBesi': '14',
            'keluhan': 'Mual ringan',
            'ket': '-',
            'pemeriksaanLeher': 'Tidak',
            'fetalWellness': 'Reaktif',
          }
        : args;

    final trimester = ((visit['bulanKe'] ?? 0) ~/ 2) + 1;

    return Scaffold(
      appBar: AppBar(title: Text('Kunjungan ke-${visit['bulanKe']}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary card
            Card(
              color: _trimesterColor(trimester).withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _summaryChip('BP', '${visit['bp']}', Icons.favorite),
                    _summaryChip('BB', '${visit['bb']} kg', Icons.scale),
                    _summaryChip('NJJA', '${visit['fhr']} ctx/min', Icons.favorite_border),
                    if (visit['tfu'] != null && visit['tfu'].toString().isNotEmpty) _summaryChip('TFU', '${visit['tfu']} cm', Icons.height),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Pemeriksaan detail
            _sectionTitle('Pemeriksaan Fisik'),
            Card(
              child: Column(
                children: [
                  _infoRow(context, 'Tekanan Darah', '${visit['bp']} mmHg', Icons.favorite),
                  _infoRow(context, 'Berat Badan', '${visit['bb']} kg', Icons.scale),
                  if (visit['bb'] != null) _riskBadge('Berat Badan', visit['bb'], (v) => v < 45 || v > 90),
                  _infoRow(context, 'LILA', '${visit['lila'] ?? '-'} cm', Icons.straighten),
                  if (visit['lila'] != null) _riskBadge('LILA', visit['lila'], (v) => v < 23),
                  _infoRow(context, 'Nadu Jantung Janin', '${visit['fhr']} ctx/min', Icons.favorite_border),
                  if (visit['fhr'] != null) _riskBadge('NJJA', visit['fhr'], (v) => v < 110 || v > 160),
                  _infoRow(context, 'Tinggi Fundus Uteri', '${visit['tfu'] ?? '-'} cm', Icons.height),
                  if (visit['tfu'] != null) _riskBadge('TFU', visit['tfu'], (v) => v < 10 || v > 40),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Suplementasi & Vaksinasi
            _sectionTitle('Suplementasi & Vaksinasi'),
            Card(
              child: Column(
                children: [
                  _infoRow(context, 'Imunisasi TT', visit['imunisasiTT'] ?? '-', Icons.vaccines),
                  _infoRow(context, 'Tablet Zat Besi', '${visit['tabletBesi'] ?? '-'} tablet', Icons.medication),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Keluhan
            _sectionTitle('Keluhan & Gejala'),
            Card(
              child: Column(
                children: [
                  _infoRow(context, 'Keluhan Utama', visit['keluhan'] ?? '-', Icons.favorite),
                  _infoRow(context, 'Tes Ketona', visit['ket'] ?? '-', Icons.science),
                  _infoRow(context, 'Pemeriksaan Leher Rahim', visit['pemeriksaanLeher'] ?? '-', Icons.pregnant_woman),
                  _infoRow(context, 'Fetal Wellness', visit['fetalWellness'] ?? '-', Icons.child_care),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.print_outlined),
              label: const Text('Cetak Rekaman'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate back to monitoring list
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  Color _trimesterColor(int t) {
    switch (t) {
      case 1: return Colors.blue;
      case 2: return Colors.green;
      case 3: return Colors.orange;
      default: return Colors.grey;
    }
  }

  Widget _summaryChip(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 28),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoRow(BuildContext ctx, String label, String value, [IconData? icon]) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          if (icon != null) Icon(icon, size: 20, color: Theme.of(ctx).colorScheme.primary),
          const SizedBox(width: 8),
          SizedBox(width: 130, child: Text(label, style: TextStyle(color: Colors.grey.shade700))),
          const Text(': ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  /// Optional row that shows risk badge conditionally
  Widget _riskBadge(String label, double value, bool Function(double) isHighRisk) {
    if (isHighRisk(value)) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              Icon(Icons.warning_amber, size: 18, color: Colors.red[700]),
              const SizedBox(width: 8),
              Expanded(child: Text('$label ($value) — ⚠ Risiko!', style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.w500))),
            ],
          ),
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              Icon(Icons.check_circle, size: 18, color: Colors.green[700]),
              const SizedBox(width: 8),
              Expanded(child: Text('$label ($value) — Normal ✓', style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w500))),
            ],
          ),
        ),
      );
    }
  }
}
