class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.ticketId,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String ticketId;
  final DateTime createdAt;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      ticketId: ticketId,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
