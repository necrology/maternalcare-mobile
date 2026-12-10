import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:provider/provider.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/pasien/pasien_list_screen.dart';
import '../screens/monitoring/monitoring_screen.dart';
import '../screens/profile/profile_screen.dart';

/// Main shell — mirrors the 3-tab Material 3 bottom bar in android.html.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Warm the patient cache once the shell mounts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PatientProvider>();
      if (provider.patients.isEmpty) provider.fetchPatients();
    });
  }

  final _tabs = const [
    _TabSpec(label: 'Beranda', icon: Icons.monitor_heart_outlined, activeIcon: Icons.monitor_heart),
    _TabSpec(label: 'Pasien', icon: Icons.people_outline, activeIcon: Icons.people),
    _TabSpec(label: 'Riwayat', icon: Icons.assignment_outlined, activeIcon: Icons.assignment),
    _TabSpec(label: 'Profil', icon: Icons.person_outline, activeIcon: Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          DashboardScreen(),
          PasienListScreen(),
          MonitoringScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        currentIndex: _currentIndex,
        tabs: _tabs,
        onTap: (i) => setState(() => _currentIndex = i),
        onAdd: () => setState(() => _currentIndex = 2),
      ),
    );
  }
}

class _TabSpec {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _TabSpec({required this.label, required this.icon, required this.activeIcon});
}

/// Material 3 navigation bar with a pill highlight, as in the template.
class _BottomBar extends StatelessWidget {
  final int currentIndex;
  final List<_TabSpec> tabs;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  const _BottomBar({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(tabs.length, (i) {
              final active = i == currentIndex;
              final t = tabs[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                          decoration: BoxDecoration(
                            color: active ? AppTheme.primarySoft : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Icon(
                            active ? t.activeIcon : t.icon,
                            size: 22,
                            color: active ? AppTheme.primaryColor : AppTheme.mutedLight,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          t.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                            color: active ? AppTheme.primaryColor : AppTheme.mutedLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
