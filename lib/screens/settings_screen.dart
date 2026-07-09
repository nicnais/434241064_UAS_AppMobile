import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_user.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final isAdmin = controller.currentUser!.role == UserRole.admin;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Setting', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Dark'),
                ),
              ],
              selected: {controller.themeMode},
              onSelectionChanged: (value) {
                controller.setThemeMode(value.first);
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: ListTile(
            leading: Icon(Icons.api),
            title: Text('Backend Service'),
            subtitle:
                Text('Mock service aktif. Siap diganti REST/Supabase/FCM.'),
            trailing: Icon(Icons.check_circle_outline),
          ),
        ),
        if (isAdmin) ...[
          const SizedBox(height: 18),
          Text('Kelola Pengguna',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          for (final user in controller.users)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(user.name.substring(0, 1).toUpperCase()),
                ),
                title: Text(user.name),
                subtitle: Text('${user.email} - ${user.role.label}'),
                trailing: Switch(
                  value: user.isActive,
                  onChanged: user.id == controller.currentUser!.id
                      ? null
                      : (_) => _toggleUser(context, user),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Future<void> _toggleUser(BuildContext context, AppUser user) async {
    final controller = AppScope.of(context);
    final error = await controller.toggleUserActive(user);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (user.isActive
                  ? 'Pengguna dinonaktifkan.'
                  : 'Pengguna diaktifkan.'),
        ),
      ),
    );
  }
}
