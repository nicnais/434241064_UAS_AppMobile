import 'package:flutter/material.dart';

import 'core/app_controller.dart';
import 'data/mysql_ticket_repository.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';

void main() {
  final controller = AppController(MySqlTicketRepository())..bootstrap();
  runApp(EHelpdeskApp(controller: controller));
}

class EHelpdeskApp extends StatelessWidget {
  const EHelpdeskApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'E-Ticketing Helpdesk',
            themeMode: controller.themeMode,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF0F766E),
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF22C55E),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: controller.hasBootstrapped
                ? controller.currentUser == null
                    ? const AuthScreen()
                    : const MainShell()
                : const SplashScreen(),
          );
        },
      ),
    );
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan');
    return scope!.notifier!;
  }
}
