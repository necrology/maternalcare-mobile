import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/models/monitoring_model.dart' show MonitoringRecord;
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/widgets/empty_state.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Mock ANC visits data
  final List<Map<String, dynamic>> _mockVisits = [
    {'id': '1', 'bulanKe': 2, 'bp': '110/70', 'bb': 52.0, 'fhr': 140, 'tfu': null, 'imunisasiTT': 'Belum', 'tabletBesi': '0', 'keluhan': '-',},
    {'id': '2', 'bulanKe': 3, 'bp': '112/72', 'bb': 53.5, 'fhr': 145, 'tfu': 15, 'imunisasiTT': 'Ke-1', 'tabletBesi': '14', 'keluhan': 'Mual ringan'},
    {'id': '3', 'bulanKe': 5, 'bp': '118/76', 'bb': 56.0, 'fhr': 142, 'tfu': 22, 'immunisasiTT': 'Ke-1', 'tabletBesi': '28', 'keluhan': '-'},
    {'id': '4', 'bulanKe': 7, 'bp': '116/74', 'bb': 59.0, 'fhr': 148, 'tfu': 28, 'immunisasiTT': 'Ke-2', 'tabletBesi': '28', 'keluhan': 'Nyeri punggung'},
  ];

  @override
  Widget build(BuildContext context) {
    final trimesterFilter = _tabController.index;
    final filtered = _mockVisits.where((v) {
      final trimester = (v['bulanKe'] ~/ 2) + 1;
      return trimesterFilter == 2 || trimester <= trimesterFilter + 1;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring ANC'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Semua'), Tab(text: 'Trimester 1'), Tab(text: 'Trimester 2'), Tab(text: 'Trimester 3')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: List.generate(4, (idx) {
          final visits = idx == 0 ? _mockVisits : _mockVisits.where((v) => (v['bulanKe'] ~/ 2) + 1 == idx + 1).toList();
          if (visits.isEmpty) {
            return const EmptyState(title: 'Tidak ada kunjungan pada periode ini');
          }
          return ListView.builder(
            itemCount: visits.length,
            itemBuilder: (context, index) {
              final visit = visits[index];
              return _buildVisitCard(context, visit);
            },
          );
        }),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, RouteConstants.tambahMonitoring),
        icon: const Icon(Icons.local_hospital),
        label: const Text('Kunjungan Baru'),
      ),
    );
  }

  Widget _buildVisitCard(BuildContext context, Map<String, dynamic> visit) {
    final trimester = (visit['bulanKe'] ~/ 2) + 1;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Text('${visit['bulanKe']}', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
        ),
        title: Text('Kunjungan ke-${visit['bulanKe']}'),
        subtitle: Text('Trimester $trimester • BP: ${visit['bp']}'),
        trailing: Chip(label: Text('${visit['bulanKe']} bulan')),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16, runSpacing: 12,
              children: [
                _metricRow('Tekanan Darah', visit['bp']),
                _metricRow('Berat Badan', '${visit['bb']} kg'),
                _metricRow('NJJA', '${visit['fhr']} ctx/min'),
                if (visit['tfu'] != null) _metricRow('Tinggi Fundus', '${visit['tfu']} cm'),
                _metricRow('Imunisasi TT', visit['imunisasiTT']),
                _metricRow('Tablet Besi', '${visit['tabletBesi']} tablet'),
                if (visit['keluhan'] != '-') _metricRow('Keluhan', visit['keluhan']),
              ],
            ),
          ),
        ],
        onExpansionChanged: (expanded) {},
      ),
    );
  }

  Widget _metricRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
