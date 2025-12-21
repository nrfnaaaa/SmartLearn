import 'package:firebase_messaging/firebase_messaging.dart';
import '../firebase-backend/firebase_service.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseService _firebaseService = FirebaseService();

  Future<void> initNotifications() async {
    await _fcm.requestPermission();
    String? token = await _fcm.getToken();
    print("FCM Token: $token");
  }

  Future<void> sendNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    await _firebaseService.storeData(
      'notifications',
      DateTime.now().millisecondsSinceEpoch.toString(),
      {
        'user_id': userId,
        'title': title,
        'message': message,
        'date_time': DateTime.now().toIso8601String(),
      },
    );
  }
}
