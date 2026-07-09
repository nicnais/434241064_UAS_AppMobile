import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../main.dart';
import 'ticket_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final notifications = controller.notifications;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Notification', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        const Text(
            'Pemberitahuan aktivitas tiket dan navigasi ke detail tiket.'),
        const SizedBox(height: 16),
        if (notifications.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Belum ada notifikasi.'),
            ),
          )
        else
          for (final notification in notifications)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(
                    notification.isRead
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                  ),
                ),
                title: Text(notification.title),
                subtitle: Text(
                  '${notification.message}\n${formatDateTime(notification.createdAt)}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  controller.markNotificationRead(notification);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TicketDetailScreen(
                        ticketId: notification.ticketId,
                      ),
                    ),
                  );
                },
              ),
            ),
      ],
    );
  }
}
