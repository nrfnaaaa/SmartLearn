class AppNotification {
  final String notificationId;
  final String title;
  final String message;
  final DateTime dateTime;

  AppNotification({
    required this.notificationId,
    required this.title,
    required this.message,
    required this.dateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'notification_id': notificationId,
      'title': title,
      'message': message,
      'date_time': dateTime.toIso8601String(),
    };
  }
}
