import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../firebase-backend/firebase_service.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseService _firebaseService = FirebaseService();
  late final FlutterLocalNotificationsPlugin _localNotifications;

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal() {
    _localNotifications = FlutterLocalNotificationsPlugin();
  }

  Future<void> initNotifications(String userId) async {
    // Request permission
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      announcement: true,
    );

    // Initialize local notifications
    await _initLocalNotifications();

    // Get and store FCM token
    await _saveTokenToFirestore(userId);

    // Set up message handlers
    _setupFirebaseMessageHandlers();

    // Configure for iOS
    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _initLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);

    // Create notification channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'learning_updates',
      'Learning Updates',
      description: 'Notifications for new materials and quizzes',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _saveTokenToFirestore(String userId) async {
    try {
      String? token = await _fcm.getToken();

      if (token != null) {
        print("FCM Token: $token");

        // Save token to Firestore under user's document
        await _firebaseService.storeData(
          'users',
          userId,
          {
            'fcmToken': token,
            'tokenUpdatedAt': DateTime.now().toIso8601String(),
          },
          merge: true,
        );

        // Also store in a separate tokens collection for Cloud Functions
        await _firebaseService.storeData(
          'user_tokens',
          token,
          {
            'userId': userId,
            'token': token,
            'userType': 'student', // This should come from user profile
            'createdAt': DateTime.now().toIso8601String(),
          },
        );
      }
    } catch (e) {
      print('Error saving FCM token: $e');
    }
  }

  void _setupFirebaseMessageHandlers() {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received: ${message.notification?.title}');
      _showLocalNotification(message);
    });

    // Handle when app is in background but opened
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('App opened from background notification');
      _handleNotificationNavigation(message.data);
    });

    // Handle when app is terminated and opened from notification
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print('App opened from terminated state');
        _handleNotificationNavigation(message.data);
      }
    });
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'learning_updates',
      'Learning Updates',
      channelDescription: 'Notifications for new materials and quizzes',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      0,
      message.notification?.title,
      message.notification?.body,
      platformDetails,
      payload: message.data['type'] ?? '',
    );
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    final type = data['type'];
    final itemId = data['itemId'];
    final courseId = data['courseId'];

    // Use your navigation service or context to navigate
    // Example: Navigator.pushNamed(context, '/$type/$itemId');
    print('Navigate to: $type with ID: $itemId');
  }

  // For testing: Send notification manually
  Future<void> sendTestNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    required String itemId,
  }) async {
    try {
      // Get user's FCM token
      final userDoc = await _firebaseService.getDocument('users', userId);
      final token = userDoc?['fcmToken'];

      if (token != null) {
        // Store notification in Firestore
        await _storeNotificationInFirestore(
          userId: userId,
          title: title,
          message: message,
          type: type,
          itemId: itemId,
        );

        // Send via HTTP (you'll need http package)
        // await _sendPushNotification(token, title, message, type, itemId);
      }
    } catch (e) {
      print('Error sending test notification: $e');
    }
  }

  Future<void> _storeNotificationInFirestore({
    required String userId,
    required String title,
    required String message,
    required String type,
    required String itemId,
  }) async {
    final notificationId = DateTime.now().millisecondsSinceEpoch.toString();

    await _firebaseService.storeData(
      'notifications',
      notificationId,
      {
        'notificationId': notificationId,
        'userId': userId,
        'title': title,
        'message': message,
        'type': type, // 'material', 'quiz', 'announcement'
        'itemId': itemId,
        'dateTime': DateTime.now().toIso8601String(),
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
  }

  // Get user notifications
  Future<List<AppNotification>> getUserNotifications(String userId) async {
    try {
      final data = await _firebaseService.getCollectionWithQuery(
        'notifications',
        'userId',
        userId,
      );

      return data.docs.map((doc) {
        return AppNotification.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  // Mark as read
  Future<void> markAsRead(String notificationId) async {
    await _firebaseService.updateData(
      'notifications',
      notificationId,
      {'isRead': true},
    );
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    await _firebaseService.deleteData('notifications', notificationId);
  }
}