import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Assuming go_router for navigation

// OrderHistoryService to handle Firestore operations
class OrderHistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of orders for the current user
  Stream<List<Map<String, dynamic>>> getOrders() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Stream.empty(); // Return empty stream if no user
    }

    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'id': doc.id,
              'orderDate': (data['orderDate'] as Timestamp).toDate(),
              'totalAmount': data['totalAmount'] ?? 0.0,
              'items': data['items'] as List<dynamic>? ?? [],
              'status': data['status'] ?? 'Unknown',

            };
          }).toList(),
        );
  }

  Future<String?> createOrder({
    required double totalAmount,
    required List<Map<String, dynamic>> items,
    String status = 'Pending', //
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return null; // Return null if no user is logged in
    }

    try {
      final orderData = {
        'userId': user.uid,
        'orderDate':
            FieldValue.serverTimestamp(), // Use server timestamp for consistency
        'totalAmount': totalAmount,
        'items': items,
        'status': status,
        'comment': [],
      };

      final docRef = await _firestore.collection('orders').add(orderData);
      return docRef.id; // Return the generated order ID
    } catch (e) {
      print('Error creating order: $e'); // Log error for debugging
      return null; // Return null on failure
    }
  }
}

// Example Firestore Order Structure (add this to your Firestore setup)
// {
//   "userId": "userUidFromFirebaseAuth",
//   "orderDate": Timestamp.now(),
//   "totalAmount": 49.99,
//   "items": [
//     {"id": "prod1", "name": "Item 1", "price": 24.99, "quantity": 2},
//     {"id": "prod2", "name": "Item 2", "price": 24.99, "quantity": 1}
//   ],
//   "status": "Delivered"
// }
