import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/widgets/stat_card_widget.dart';
import 'package:maternalcare/widgets/empty_state.dart';
import 'package:maternalcare/widgets/loading_overlay.dart';
import 'package:maternalcare/routes/app_routes.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;

  final List<Map<String, dynamic>> _mockStats = [
    {'label': 'Ibu Hamil Aktif', 'value': '47', 'icon': Icons.people, 'color': Colors.pink},
    {'label': 'Risiko Tinggi', 'value': '8', 'icon': Icons.warning, 'color': Colors.red},
    {'label': 'HPL Bulan Ini', 'value': '12', 'icon': Icons.calendar_today, 'color': Colors.orange},
    {'label': 'Kehamilan Penuh', 'value': '35', 'icon': Icons.check_circle, 'color': Colors.green},
  ];

  final List<Map<String, dynamic>> _mockRecentPatients = [
    {'nama': 'Siti Aminah', 'usia': '36 minggu', 'status': 'Normal', 'hpl': '15 Jan 2027'},
    {'nama': 'Dewi Lestari', 'usia': '28 minggu', 'status': 'Risiko Tinggi', 'hpl': '28 Des 2026'},
    {'nama': 'Nur Fadilah', 'usia': '12 minggu', 'status': 'Normal', 'hpl': '5 Apr 2027'},
    {'nama': 'Rina Wati', 'usia': '32 minggu', 'status': 'Normal', 'hpl': '8 Feb 2027'},
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _loading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome + Logout
              Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang,',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          Text(
                            auth.user?.name ?? 'Admin',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: () {
                          auth.logout();
                          Navigator.of(context).pushReplacementNamed(RouteConstants.login);
                        },
                        tooltip: 'Keluar',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              // Stat Cards Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                ),
                itemCount: _mockStats.length,
                itemBuilder: (context, index) {
                  final stat = _mockStats[index];
                  return StatCardWidget(
                    label: stat['label'] as String,
                    value: stat['value'] as String,
                    icon: stat['icon'] as IconData,
                    color: stat['color'] as Color,
                  );
                },
              ),
              const SizedBox(height: 24),
              // Quick Actions
              const Text('Aksi Cepat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _quickActionCard(
                      icon: Icons.person_add,
                      label: 'Tambah Pasien',
                      onTap: () => Navigator.pushNamed(context, RouteConstants.tambahPasien),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _quickActionCard(
                      icon: Icons.local_hospital,
                      label: 'Kunjungan Baru',
                      onTap: () => Navigator.pushNamed(context, RouteConstants.tambahMonitoring),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Recent Patients
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Pasien Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, RouteConstants.pasienList),
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _mockRecentPatients.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final patient = _mockRecentPatients[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      child: const Icon(Icons.person, color: Colors.pink),
                    ),
                    title: Text(patient['nama'] as String),
                    subtitle: Text(patient['usia'] as String),
                    trailing: Chip(
                      label: Text(patient['status'] as String, style: const TextStyle(fontSize: 12)),
                      backgroundColor: patient['status'] == 'Normal'
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: patient['status'] == 'Normal' ? Colors.green[700] : Colors.red[700],
                      ),
                    ),
                    onTap: () => Navigator.pushNamed(context, RouteConstants.pasienDetail),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
