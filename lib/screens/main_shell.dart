import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_user.dart';
import 'create_ticket_screen.dart';
import 'dashboard_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'ticket_list_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _screens = const [
    DashboardScreen(),
    TicketListScreen(),
    CreateTicketScreen(),
    NotificationsScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final user = controller.currentUser!;
    final wide = MediaQuery.sizeOf(context).width >= 820;
    final destinations = [
      const NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: 'Dashboard',
      ),
      const NavigationDestination(
        icon: Icon(Icons.list_alt_outlined),
        selectedIcon: Icon(Icons.list_alt),
        label: 'Tiket',
      ),
      const NavigationDestination(
        icon: Icon(Icons.add_circle_outline),
        selectedIcon: Icon(Icons.add_circle),
        label: 'Buat',
      ),
      NavigationDestination(
        icon: Badge.count(
          count: controller.unreadNotificationCount,
          isLabelVisible: controller.unreadNotificationCount > 0,
          child: const Icon(Icons.notifications_outlined),
        ),
        selectedIcon: Badge.count(
          count: controller.unreadNotificationCount,
          isLabelVisible: controller.unreadNotificationCount > 0,
          child: const Icon(Icons.notifications),
        ),
        label: 'Notif',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profil',
      ),
      const NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: 'Setting',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('E-Ticketing Helpdesk - ${user.role.label}'),
        actions: [
          IconButton(
            tooltip: 'Dark/light mode',
            onPressed: controller.toggleTheme,
            icon: Icon(
              controller.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _index,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: destinations.map((item) {
                return NavigationRailDestination(
                  icon: item.icon,
                  selectedIcon: item.selectedIcon,
                  label: Text(item.label),
                );
              }).toList(),
            ),
          Expanded(child: _screens[_index]),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: destinations,
            ),
    );
  }
}
