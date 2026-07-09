import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';
import '../widgets/ticket_card.dart';
import 'ticket_detail_screen.dart';

class TicketListScreen extends StatelessWidget {
  const TicketListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final tickets = controller.visibleTickets;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('List Tiket', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(_scopeText(controller.currentUser!.role.label)),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: controller.ticketFilter == null,
                  label: const Text('Semua'),
                  avatar: const Icon(Icons.all_inbox, size: 18),
                  onSelected: (_) => controller.setTicketFilter(null),
                ),
              ),
              for (final status in TicketStatus.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: controller.ticketFilter == status,
                    label: Text(status.label),
                    onSelected: (_) => controller.setTicketFilter(status),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (tickets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Tidak ada tiket pada filter ini.'),
            ),
          )
        else
          for (final ticket in tickets)
            TicketCard(
              ticket: ticket,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TicketDetailScreen(ticketId: ticket.id),
                ),
              ),
            ),
        if (controller.hasMoreTickets)
          OutlinedButton.icon(
            onPressed: controller.loadMoreTickets,
            icon: const Icon(Icons.expand_more),
            label: const Text('Muat lagi'),
          ),
      ],
    );
  }

  String _scopeText(String role) {
    return switch (role) {
      'Admin' => 'Admin melihat seluruh tiket yang masuk.',
      'Helpdesk' => 'Helpdesk melihat tiket yang ditugaskan.',
      _ => 'Pengguna melihat tiket yang dibuat sendiri.',
    };
  }
}
