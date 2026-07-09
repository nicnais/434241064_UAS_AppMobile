import '../../models/ticket.dart';

/// Konversi [Ticket] beserta relasinya (comment, history) ke/dari JSON
/// yang dikirim/diterima dari REST API (backend/api/tickets.php).
extension TicketMapper on Ticket {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'priority': priority.name,
      'status': status.name,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'assignedToId': assignedToId,
      'assignedToName': assignedToName,
      'attachments': attachments,
      'comments': comments.map((item) => item.toJson()).toList(),
      'history': history.map((item) => item.toJson()).toList(),
      'isDeleted': isDeleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

extension TicketCommentMapper on TicketComment {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'authorName': authorName,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

extension TicketHistoryMapper on TicketHistory {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'actorId': actorId,
      'actorName': actorName,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

Ticket ticketFromJson(Map<String, dynamic> json) {
  return Ticket(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    category: _categoryFromString(json['category'] as String),
    priority: _priorityFromString(json['priority'] as String),
    status: _statusFromString(json['status'] as String),
    requesterId: json['requesterId'] as String,
    requesterName: json['requesterName'] as String? ?? '-',
    assignedToId: json['assignedToId'] as String?,
    assignedToName: json['assignedToName'] as String?,
    attachments: ((json['attachments'] as List<dynamic>?) ?? const [])
        .map((item) => item as String)
        .toList(),
    comments: ((json['comments'] as List<dynamic>?) ?? const [])
        .map((item) => _commentFromJson(item as Map<String, dynamic>))
        .toList(),
    history: ((json['history'] as List<dynamic>?) ?? const [])
        .map((item) => _historyFromJson(item as Map<String, dynamic>))
        .toList(),
    isDeleted: json['isDeleted'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}

TicketComment _commentFromJson(Map<String, dynamic> json) {
  return TicketComment(
    id: json['id'] as String,
    authorId: json['authorId'] as String,
    authorName: json['authorName'] as String? ?? '-',
    message: json['message'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

TicketHistory _historyFromJson(Map<String, dynamic> json) {
  return TicketHistory(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    actorId: json['actorId'] as String? ?? '',
    actorName: json['actorName'] as String? ?? 'Sistem',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

TicketCategory _categoryFromString(String value) {
  return TicketCategory.values.firstWhere(
    (item) => item.name == value,
    orElse: () => TicketCategory.service,
  );
}

TicketPriority _priorityFromString(String value) {
  return TicketPriority.values.firstWhere(
    (item) => item.name == value,
    orElse: () => TicketPriority.medium,
  );
}

TicketStatus _statusFromString(String value) {
  return TicketStatus.values.firstWhere(
    (item) => item.name == value,
    orElse: () => TicketStatus.open,
  );
}
