import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';
import '../widgets/section_header.dart';
import '../widgets/ticket_card.dart';
import 'ticket_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final stats = controller.statusStats;
    final recentTickets = controller.scopedTickets.take(4).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Halo, ${controller.currentUser!.name}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          _subtitle(controller.currentUser!.role.label),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 760 ? 5 : 2;
            return GridView.count(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _StatTile(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Total Tiket',
                  value: controller.totalTickets,
                ),
                _StatTile(
                  icon: Icons.mark_email_unread_outlined,
                  label: TicketStatus.open.label,
                  value: stats[TicketStatus.open] ?? 0,
                ),
                _StatTile(
                  icon: Icons.assignment_ind_outlined,
                  label: TicketStatus.assigned.label,
                  value: stats[TicketStatus.assigned] ?? 0,
                ),
                _StatTile(
                  icon: Icons.sync,
                  label: TicketStatus.inProgress.label,
                  value: stats[TicketStatus.inProgress] ?? 0,
                ),
                _StatTile(
                  icon: Icons.done_all,
                  label: TicketStatus.closed.label,
                  value: stats[TicketStatus.closed] ?? 0,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        const SectionHeader(title: 'Aktivitas Tiket Terbaru'),
        if (recentTickets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Belum ada tiket untuk ditampilkan.'),
            ),
          )
        else
          for (final ticket in recentTickets)
            TicketCard(
              ticket: ticket,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TicketDetailScreen(ticketId: ticket.id),
                ),
              ),
            ),
      ],
    );
  }

  String _subtitle(String role) {
    return switch (role) {
      'Admin' => 'Statistik sistem dan seluruh tiket masuk.',
      'Helpdesk' => 'Statistik tiket yang ditugaskan kepada Anda.',
      _ => 'Statistik tiket yang Anda buat.',
    };
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            Text(
              '$value',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
