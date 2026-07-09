import 'package:flutter/material.dart';

import '../models/ticket.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TicketStatus.open => Colors.blue,
      TicketStatus.assigned => Colors.purple,
      TicketStatus.inProgress => Colors.orange,
      TicketStatus.closed => Colors.green,
    };
    return _Badge(label: status.label, color: color);
  }
}

class PriorityBadge extends StatelessWidget {
  const PriorityBadge(this.priority, {super.key});

  final TicketPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      TicketPriority.low => Colors.teal,
      TicketPriority.medium => Colors.amber,
      TicketPriority.high => Colors.deepOrange,
      TicketPriority.critical => Colors.red,
    };
    return _Badge(label: priority.label, color: color);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color.shade700,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
