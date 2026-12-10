import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// "Profil" tab — account summary and session actions.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final name = user?.name ?? 'Pengguna';
    final email = user?.email ?? '-';
    final role = user?.role ?? '-';

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        title: const Text(
          'Profil & Pengaturan',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          McCard(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF14B8A6), Color(0xFF059669)]),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    name.isNotEmpty ? name.characters.first.toUpperCase() : '?',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 10),
                Text(name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(email, style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppTheme.primaryBorder),
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.primaryHover),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          McCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _row(Icons.person_outline, 'Nama', name),
                _divider(),
                _row(Icons.mail_outline, 'Email', email),
                _divider(),
                _row(Icons.badge_outlined, 'Peran', role),
                _divider(),
                _row(Icons.verified_user_outlined, 'Status', 'Aktif'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          McCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: AppTheme.primarySoft, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.favorite, size: 16, color: AppTheme.primaryColor),
                    ),
                    const SizedBox(width: 10),
                    const Text('Tentang Aplikasi',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'MaternalCare — sistem informasi pemantauan tanda-tanda vital ibu hamil dan '
                  'kunjungan ANC. Data tersimpan aman di server dengan sesi terautentikasi (JWT).',
                  style: TextStyle(fontSize: 11, height: 1.5, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: AppTheme.dangerBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushNamedAndRemoveUntil(context, RouteConstants.login, (_) => false);
            },
            icon: const Icon(Icons.logout, size: 16, color: AppTheme.dangerColor),
            label: const Text('Keluar dari Akun',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.dangerColor)),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppTheme.mutedLight),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
            const Spacer(),
            Text(value,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
          ],
        ),
      );

  Widget _divider() => Divider(height: 1, color: AppTheme.borderSoft, indent: 14, endIndent: 14);
}
