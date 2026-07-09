import '../../models/app_notification.dart';

AppNotification appNotificationFromJson(Map<String, dynamic> json) {
  return AppNotification(
    id: json['id'] as String,
    title: json['title'] as String,
    message: json['message'] as String,
    ticketId: json['ticketId'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    isRead: json['isRead'] as bool? ?? false,
  );
}
