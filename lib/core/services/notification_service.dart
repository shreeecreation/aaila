import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Initialize FCM and local notifications
  Future<void> initialize() async {
    // Request permission for notifications (iOS requires this)
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Set foreground notification presentation options
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Handle foreground messages - Show local notification here
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Received foreground message: ${message.notification?.title}');
      _showLocalNotification(message); // Display custom notification
    });

    // Handle background/terminated messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Get and save FCM token (optional)
    // String? token = await FirebaseMessaging.instance.getToken();
    // debugPrint('FCM Token: $token');
  }

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings(
          '@mipmap/ic_launcher',
        ); // Or your custom icon

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        // Handle tap on notification (e.g., navigate to NotificationScreen)
        debugPrint('Notification tapped: ${response.payload}');
      },
    );

    // Create Android channel for high-priority notifications
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // Matches AndroidManifest
      'High Importance Notifications', // Title
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // Show local notification from FCM message
  Future<void> _showLocalNotification(RemoteMessage message) async {
    if (message.notification != null) {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription:
                'This channel is used for important notifications.',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            icon: '@mipmap/ic_launcher',
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000, // Unique ID
        message.notification!.title ?? 'No Title',
        message.notification!.body ?? 'No Body',
        details,
        payload: message.data
            .toString(), // Optional: Pass data for handling tap
      );
    }
  }

  // Fetch global notifications from Firestore (unchanged)
 Stream<List<Map<String, dynamic>>> getNotifications() {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(currentUser.uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => {
                  'id': doc.id,
                  'title': doc['title'] ?? 'No Title',
                  'message': doc['message'] ?? doc['body'] ?? 'No Message',
                  'phoneNumber': doc['phoneNumber'] ?? '',
                  'orderId': doc['orderId'] ?? '',
                  'type': doc['type'] ?? 'general',
                  'userId': doc['userId'] ?? '',
                  'read': doc['read'] ?? false,
                  'timestamp':
                      (doc['timestamp'] as Timestamp?)?.toDate() ??
                      DateTime.now(),
                },
              )
              .toList(),
        );
  }
  // DELETE NOTIFICATION
Future<void> deleteNotification(String notificationId) async {
  final User? currentUser = _auth.currentUser;
  if (currentUser == null) return;

  await _firestore
      .collection('users')
      .doc(currentUser.uid)
      .collection('notifications')
      .doc(notificationId)
      .delete();

  // Decrement unread count if it was unread
  await _firestore.collection('users').doc(currentUser.uid).update({
    'unreadNotifications': FieldValue.increment(-1),
  });
}

// MARK AS READ
Future<void> markNotificationAsRead(String notificationId) async {
  final User? currentUser = _auth.currentUser;
  if (currentUser == null) return;

  await _firestore
      .collection('users')
      .doc(currentUser.uid)
      .collection('notifications')
      .doc(notificationId)
      .update({'read': true});

  // Decrement unread count
  await _firestore.collection('users').doc(currentUser.uid).update({
    'unreadNotifications': FieldValue.increment(-1),
  });
}
  }
  
// Background message handler (unchanged)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling background message: ${message.notification?.title}');
  // Optionally save to Firestore here too, if needed
}
