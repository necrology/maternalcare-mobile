import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/services/local_storage.dart';
import 'package:maternalcare/constants/app_strings.dart';
import 'package:maternalcare/routes/app_routes.dart';

/// Profile & settings screen
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.navProfile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User info card
            Consumer<AuthProvider>(
              builder: (context, auth, _) {
                final user = auth.user;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          child: Icon(Icons.person, size: 48, color: Theme.of(context).colorScheme.primary),
                        ),
                        const SizedBox(height: 12),
                        Text(user?.name ?? 'User', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        Text(user?.email ?? '', style: TextStyle(color: Colors.grey.shade600)),
                        const SizedBox(height: 8),
                        Chip(label: Text(user?.role == 'admin' ? 'Administrator' : 'Operator', style: TextStyle(color: Theme.of(context).colorScheme.primary))),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Menu items
            _menuCard(
              context,
              icon: Icons.settings,
              title: 'Pengaturan Akun',
              onTap: () {},
            ),
            _menuCard(
              context,
              icon: Icons.notifications,
              title: 'Notifikasi',
              onTap: () {},
            ),
            _menuCard(
              context,
              icon: Icons.dark_mode,
              title: 'Mode Gelap',
              trailing: Switch(
                value: Theme.of(context).brightness == Brightness.dark,
                onChanged: (v) {},
              ),
              onTap: () {},
            ),
            _menuCard(
              context,
              icon: Icons.info_outline,
              title: 'Tentang Aplikasi',
              subtitle: 'Versi 1.0.0',
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Tentang MaternalCare'),
                    content: const Text('Sistem Informasi Kesehatan Ibu dan Anak\nVersi 1.0.0\n\n© 2025 MaternalCare Team'),
                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Logout button
            OutlinedButton.icon(
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Keluar'),
                    content: Text(AppStrings.confirmLogout),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya')),
                    ],
                  ),
                ).then((confirmed) async {
                  if (confirmed == true && mounted) {
                    await LocalStorage.clearAuth();
                    context.read<AuthProvider>().logout();
                    Navigator.of(context).pushNamedAndRemoveUntil(RouteConstants.login, (route) => false);
                  }
                });
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Keluar', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
