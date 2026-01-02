import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationRepository {
  final NotificationService _notificationService = NotificationService();

  Future<void> sendMaterialUploadNotification({
    required String lecturerId,
    required String courseId,
    required String materialTitle,
    required List<String> studentIds,
  }) async {
    for (final studentId in studentIds) {
      await _notificationService.sendNotification(
        userId: studentId,
        title: 'New Learning Material',
        message: 'Your lecturer uploaded: $materialTitle',
        type: 'material',
        itemId: courseId,
      );
    }
  }

  Future<void> sendQuizUploadNotification({
    required String lecturerId,
    required String courseId,
    required String quizTitle,
    required List<String> studentIds,
  }) async {
    for (final studentId in studentIds) {
      await _notificationService.sendNotification(
        userId: studentId,
        title: 'New Quiz Available',
        message: 'New quiz: $quizTitle has been uploaded',
        type: 'quiz',
        itemId: courseId,
      );
    }
  }

  Future<List<AppNotification>> getStudentNotifications(String studentId) async {
    return await _notificationService.getUserNotifications(studentId);
  }

  Future<int> getUnreadCount(String studentId) async {
    final notifications = await getStudentNotifications(studentId);
    return notifications.where((n) => !n.isRead).length;
  }
}