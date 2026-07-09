import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../main.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';
import '../widgets/section_header.dart';
import '../widgets/ticket_badges.dart';
import 'tracking_screen.dart';

class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final ticket = controller.findTicket(widget.ticketId);
    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tiket')),
        body: const Center(child: Text('Tiket tidak ditemukan.')),
      );
    }

    final canManage = controller.currentUser!.role != UserRole.user;
    final canAdmin = controller.currentUser!.role == UserRole.admin;

    return Scaffold(
      appBar: AppBar(
        title: Text(ticket.id),
        actions: [
          IconButton(
            tooltip: 'Tracking',
            icon: const Icon(Icons.timeline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TrackingScreen(ticketId: ticket.id),
              ),
            ),
          ),
          if (canAdmin)
            IconButton(
              tooltip: 'Delete tiket',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteTicket(ticket),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _TicketHeader(ticket: ticket),
          const SizedBox(height: 12),
          if (canManage) _ManagementPanel(ticket: ticket),
          const SizedBox(height: 12),
          _DescriptionPanel(ticket: ticket),
          const SizedBox(height: 12),
          _HistoryPreview(ticket: ticket),
          const SizedBox(height: 12),
          _CommentPanel(
            ticket: ticket,
            controller: _commentController,
            onSend: () => _sendComment(ticket),
          ),
        ],
      ),
    );
  }

  Future<void> _sendComment(Ticket ticket) async {
    final controller = AppScope.of(context);
    final error = await controller.addComment(ticket, _commentController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Komentar terkirim.')),
    );
    if (error == null) _commentController.clear();
  }

  Future<void> _deleteTicket(Ticket ticket) async {
    final controller = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tiket'),
        content: Text('Hapus ${ticket.id} dari daftar aktif?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await controller.deleteTicket(ticket);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Tiket dihapus.')),
    );
    if (error == null) Navigator.pop(context);
  }
}

class _TicketHeader extends StatelessWidget {
  const _TicketHeader({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ticket.title,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
                '${ticket.category.label} - Dibuat ${formatDateTime(ticket.createdAt)}'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusBadge(ticket.status),
                PriorityBadge(ticket.priority),
                Chip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: Text(ticket.requesterName),
                ),
                Chip(
                  avatar: const Icon(Icons.support_agent, size: 18),
                  label: Text(ticket.assignedToName ?? 'Belum assigned'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagementPanel extends StatelessWidget {
  const _ManagementPanel({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final isAdmin = controller.currentUser!.role == UserRole.admin;
    final selectedHelpdesk = controller.activeHelpdesks
        .where((item) => item.id == ticket.assignedToId)
        .firstOrNull;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Manajemen Tiket'),
            DropdownButtonFormField<TicketStatus>(
              initialValue: ticket.status,
              decoration: const InputDecoration(
                labelText: 'Status',
                prefixIcon: Icon(Icons.published_with_changes),
                border: OutlineInputBorder(),
              ),
              items: TicketStatus.values.map((status) {
                return DropdownMenuItem(
                    value: status, child: Text(status.label));
              }).toList(),
              onChanged: (status) {
                if (status != null) controller.updateStatus(ticket, status);
              },
            ),
            if (isAdmin) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<AppUser?>(
                initialValue: selectedHelpdesk,
                hint: const Text('Pilih helpdesk'),
                decoration: const InputDecoration(
                  labelText: 'Assign Helpdesk',
                  prefixIcon: Icon(Icons.assignment_ind_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<AppUser?>(
                    value: null,
                    child: Text('Belum assigned'),
                  ),
                  for (final helpdesk in controller.activeHelpdesks)
                    DropdownMenuItem<AppUser?>(
                      value: helpdesk,
                      child: Text(helpdesk.name),
                    ),
                ],
                onChanged: (helpdesk) =>
                    controller.assignTicket(ticket, helpdesk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DescriptionPanel extends StatelessWidget {
  const _DescriptionPanel({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Detail Laporan'),
            Text(ticket.description),
            if (ticket.attachments.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final attachment in ticket.attachments)
                    Chip(
                      avatar: const Icon(Icons.attach_file, size: 18),
                      label: Text(attachment),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryPreview extends StatelessWidget {
  const _HistoryPreview({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final latest = ticket.history.reversed.take(3).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Riwayat & Tracking',
              trailing: TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TrackingScreen(ticketId: ticket.id),
                  ),
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Detail'),
              ),
            ),
            for (final item in latest)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  radius: 16,
                  child: Icon(Icons.timeline, size: 17),
                ),
                title: Text(item.title),
                subtitle: Text(
                    '${item.description}\n${formatDateTime(item.createdAt)}'),
                isThreeLine: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _CommentPanel extends StatelessWidget {
  const _CommentPanel({
    required this.ticket,
    required this.controller,
    required this.onSend,
  });

  final Ticket ticket;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Komentar / Reply'),
            if (ticket.comments.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Belum ada komentar.'),
              )
            else
              for (final comment in ticket.comments)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    child: Text(comment.authorName.substring(0, 1)),
                  ),
                  title: Text(comment.authorName),
                  subtitle: Text(
                      '${comment.message}\n${formatDateTime(comment.createdAt)}'),
                  isThreeLine: true,
                ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Tulis komentar',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Kirim komentar',
                  onPressed: onSend,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
