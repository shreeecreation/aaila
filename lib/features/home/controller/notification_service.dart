// lib/services/notification_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Initialize local notifications
  Future<void> initialize() async {
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosInitSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(initSettings);
  }

  // Send WhatsApp Order Notification
  Future<void> sendWhatsAppOrderNotification({
    required String title,
    required String message,
    required String phoneNumber,
    String? orderId,
  }) async {
    try {
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) return;

      // 1. Send Local Notification
      await _sendLocalNotification(title, message);

      // 2. Save to Firebase
      final notificationData = {
        'userId': currentUser.uid,
        'title': title,
        'message': message,
        'phoneNumber': phoneNumber,
        'orderId': orderId,
        'type': 'whatsapp_order',
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      };

      // Save notification to Firestore
      await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('notifications')
          .add(notificationData);

      // 3. Update user notifications count
      await _firestore.collection('users').doc(currentUser.uid).update({
        'unreadNotifications': FieldValue.increment(1),
        'lastNotification': FieldValue.serverTimestamp(),
      });

      print('✓ Notification sent: $title');
    } catch (e) {
      print('✗ Error sending notification: $e');
    }
  }

  // Send Local Notification
  Future<void> _sendLocalNotification(String title, String message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'whatsapp_orders',
      'WhatsApp Orders',
      channelDescription: 'Notifications for WhatsApp orders',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      message,
      notificationDetails,
    );
  }

  // Get user notifications
  Stream<List<Map<String, dynamic>>> getUserNotifications() {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(currentUser.uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Mark notification as read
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

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final notificationsRef = _firestore
        .collection('users')
        .doc(currentUser.uid)
        .collection('notifications');

    final snapshot = await notificationsRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }

    // Reset unread count
    await _firestore.collection('users').doc(currentUser.uid).update({
      'unreadNotifications': 0,
    });
  }
}