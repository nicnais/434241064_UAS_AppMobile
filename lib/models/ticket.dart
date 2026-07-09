enum TicketStatus { open, assigned, inProgress, closed }

enum TicketPriority { low, medium, high, critical }

enum TicketCategory { hardware, software, network, account, service }

extension TicketStatusText on TicketStatus {
  String get label => switch (this) {
        TicketStatus.open => 'Open',
        TicketStatus.assigned => 'Assign',
        TicketStatus.inProgress => 'In Progress',
        TicketStatus.closed => 'Closed',
      };
}

extension TicketPriorityText on TicketPriority {
  String get label => switch (this) {
        TicketPriority.low => 'Low',
        TicketPriority.medium => 'Medium',
        TicketPriority.high => 'High',
        TicketPriority.critical => 'Critical',
      };
}

extension TicketCategoryText on TicketCategory {
  String get label => switch (this) {
        TicketCategory.hardware => 'Hardware',
        TicketCategory.software => 'Software',
        TicketCategory.network => 'Network',
        TicketCategory.account => 'Account',
        TicketCategory.service => 'Layanan',
      };
}

class TicketComment {
  const TicketComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String message;
  final DateTime createdAt;
}

class TicketHistory {
  const TicketHistory({
    required this.id,
    required this.title,
    required this.description,
    required this.actorId,
    required this.actorName,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String actorId;
  final String actorName;
  final DateTime createdAt;
}

class Ticket {
  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.requesterId,
    required this.requesterName,
    required this.createdAt,
    required this.updatedAt,
    this.assignedToId,
    this.assignedToName,
    this.attachments = const [],
    this.comments = const [],
    this.history = const [],
    this.isDeleted = false,
  });

  final String id;
  final String title;
  final String description;
  final TicketCategory category;
  final TicketPriority priority;
  final TicketStatus status;
  final String requesterId;
  final String requesterName;
  final String? assignedToId;
  final String? assignedToName;
  final List<String> attachments;
  final List<TicketComment> comments;
  final List<TicketHistory> history;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  Ticket copyWith({
    String? id,
    String? title,
    String? description,
    TicketCategory? category,
    TicketPriority? priority,
    TicketStatus? status,
    String? requesterId,
    String? requesterName,
    Object? assignedToId = _sentinel,
    Object? assignedToName = _sentinel,
    List<String>? attachments,
    List<TicketComment>? comments,
    List<TicketHistory>? history,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      assignedToId: assignedToId == _sentinel
          ? this.assignedToId
          : assignedToId as String?,
      assignedToName: assignedToName == _sentinel
          ? this.assignedToName
          : assignedToName as String?,
      attachments: attachments ?? this.attachments,
      comments: comments ?? this.comments,
      history: history ?? this.history,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

const Object _sentinel = Object();
