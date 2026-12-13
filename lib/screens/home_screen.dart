import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/screens/dashboard/dashboard_screen.dart';
import 'package:maternalcare/screens/monitoring/monitoring_screen.dart';
import 'package:maternalcare/screens/profile/profile_screen.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:maternalcare/widgets/ttv_sheet.dart';

/// Root shell for the patient app — mirrors android.html 1:1:
///   · top app bar (brand + dynamic subtitle + Darurat pill)
///   · 3 tabs: Beranda / Riwayat / Data Diri
///   · floating "Input TTV" FAB above the bottom nav
///   · Material 3 bottom navigation with pill highlight
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  int _refreshKey = 0;

  static const _titles = [
    'Beranda Monitoring',
    'Riwayat Tanda Vital',
    'Data Diri Pasien',
  ];

  static const _tabs = [
    _TabSpec(label: 'Beranda', icon: Icons.monitor_heart_outlined, activeIcon: Icons.monitor_heart),
    _TabSpec(label: 'Riwayat', icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long),
    _TabSpec(label: 'Data Diri', icon: Icons.account_circle_outlined, activeIcon: Icons.account_circle),
  ];

  void _switchTab(int i) {
    if (i == _currentIndex) return;
    Feedback.forTap(context);
    setState(() => _currentIndex = i);
  }

  /// FAB → opens the TTV input sheet; on success the dashboard and history
  /// refresh so the newly saved record shows immediately.
  Future<void> _openInputTtv() async {
    Feedback.forTap(context);
    final saved = await showInputTtvSheet(context);
    if (saved == true && mounted) {
      setState(() => _refreshKey++);
    }
  }

  void _openEmergency() {
    Feedback.forTap(context);
    showEmergencySheet(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(
              subtitle: _titles[_currentIndex],
              onEmergency: _openEmergency,
            ),
            Expanded(
              child: IndexedStack(
                key: ValueKey(_refreshKey),
                index: _currentIndex,
                children: [
                  DashboardScreen(onOpenProfile: () => _switchTab(2)),
                  const MonitoringScreen(),
                  const ProfileScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _InputTtvFab(onTap: _openInputTtv),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _BottomBar(
        currentIndex: _currentIndex,
        tabs: _tabs,
        onTap: _switchTab,
      ),
    );
  }
}

// ---------------------------------------------------------------
// Top app bar — android.html header
// ---------------------------------------------------------------
class _TopBar extends StatelessWidget {
  final String subtitle;
  final VoidCallback onEmergency;

  const _TopBar({required this.subtitle, required this.onEmergency});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(McSpace.xl, McSpace.md, McSpace.lg, McSpace.md),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.borderSoft)),
      ),
      child: Row(
        children: [
          const BrandMark(size: 36),
          const SizedBox(width: McSpace.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'MaternalCare',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                    height: 1.2,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.muted,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: McSpace.sm),
          Material(
            color: AppTheme.dangerBg,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onEmergency,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.call, size: 14, color: AppTheme.dangerColor),
                    SizedBox(width: 4),
                    Text(
                      'Darurat',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.dangerColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------
// Floating action button — "Input TTV" (android.html FAB)
// ---------------------------------------------------------------
class _InputTtvFab extends StatelessWidget {
  final VoidCallback onTap;
  const _InputTtvFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(16),
        elevation: 8,
        shadowColor: AppTheme.primaryColor.withValues(alpha: .4),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 18, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  'Input TTV',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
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

// ---------------------------------------------------------------
// Material 3 bottom nav — 3 tabs, pill highlight (android.html nav)
// ---------------------------------------------------------------
class _BottomBar extends StatelessWidget {
  final int currentIndex;
  final List<_TabSpec> tabs;
  final ValueChanged<int> onTap;

  const _BottomBar({
    required this.currentIndex,
    required this.tabs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.borderSoft)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: McSpace.sm, vertical: 6),
          // Each tab owns its ink surface. Without a Material here the splash
          // is painted by a Material further up the tree, so switching tabs
          // mid-animation leaves the ripple rendered over the page that just
          // slid out of view.
          child: Material(
            type: MaterialType.transparency,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(tabs.length, (i) {
                final active = i == currentIndex;
                final t = tabs[i];
                return Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    borderRadius: BorderRadius.circular(12),
                    highlightColor: Colors.transparent,
                    splashColor: AppTheme.primaryBorder.withValues(alpha: 0.35),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
                            decoration: BoxDecoration(
                              color: active ? AppTheme.primaryBorder : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Icon(
                              active ? t.activeIcon : t.icon,
                              size: 22,
                              color: active ? AppTheme.primaryHover : AppTheme.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? AppTheme.primaryHover : AppTheme.muted,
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
      ),
    );
  }
}
