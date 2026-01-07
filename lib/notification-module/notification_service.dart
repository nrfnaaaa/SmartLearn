import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Local notifications plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ====================== INIT LOCAL NOTIFICATIONS ======================
  Future<void> initLocalNotifications() async {
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings initSettings =
    InitializationSettings(android: androidInit);

    await flutterLocalNotificationsPlugin.initialize(initSettings);
    print('✅ Local notifications initialized');
  }

  // ====================== SAVE NOTIFICATION IN FIRESTORE ======================
  Future<void> sendNotificationToStudentsUnderLecturer({
    required String lecturerId,
    required String lecturerName,
    required String title,
    required String message,
  }) async {
    try {
      // 1️⃣ Fetch all students under this lecturer
      final studentsQuery = await _firestore
          .collection('users')
          .where('lecturerId', isEqualTo: lecturerId)
          .get();

      if (studentsQuery.docs.isEmpty) {
        print("⚠️ No students found under lecturer $lecturerName");
        return;
      }

      final batch = _firestore.batch();

      for (var doc in studentsQuery.docs) {
        final studentData = doc.data();
        final studentId = doc.id;
        final studentName = studentData['fullName'] ?? 'Student';

        final notifRef = _firestore.collection('notifications').doc();
        batch.set(notifRef, {
          'studentId': studentId,
          'studentName': studentName,
          'lecturerName': lecturerName,
          'title': title,
          'message': message,
          'read': false,
          'created_at': FieldValue.serverTimestamp(),
        });

        // Optional: Show a local notification for immediate effect (only works if app is open)
        await _showLocalNotification(title, message);
      }

      await batch.commit();
      print("✅ Notifications saved to Firestore for all students under $lecturerName");
    } catch (e) {
      print("🔥 Error sending notifications: $e");
    }
  }

  // ====================== SHOW LOCAL NOTIFICATION ======================
  Future<void> _showLocalNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'smartlearn_channel',
      'SmartLearn Notifications',
      channelDescription:
      'Notifications for new learning materials, quizzes, and updates',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );

    const NotificationDetails platformDetails =
    NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformDetails,
      payload: 'Default_Screen',
    );
  }
}
