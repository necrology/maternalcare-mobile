import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_strings.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/pasien/pasien_list_screen.dart';
import '../screens/monitoring/monitoring_screen.dart';
import '../screens/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    PasienListScreen(),
    MonitoringScreen(),
    ProfileScreen(),
  ];

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: AppStrings.navHome),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: AppStrings.navPasien),
          BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: AppStrings.navMonitoring),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: AppStrings.navProfile),
        ],
      ),
    );
  }
}
