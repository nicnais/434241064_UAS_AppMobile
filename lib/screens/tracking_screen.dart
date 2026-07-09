import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../main.dart';
import '../models/ticket.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final ticket = controller.findTicket(ticketId);
    return Scaffold(
      appBar: AppBar(title: const Text('Tracking Tiket')),
      body: ticket == null
          ? const Center(child: Text('Tiket tidak ditemukan.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(ticket.title,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('${ticket.id} - ${ticket.status.label}'),
                const SizedBox(height: 18),
                for (final item in ticket.history.reversed)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.timeline, size: 18),
                      ),
                      title: Text(item.title),
                      subtitle: Text(
                        '${item.description}\nOleh ${item.actorName} - ${formatDateTime(item.createdAt)}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
              ],
            ),
    );
  }
}
