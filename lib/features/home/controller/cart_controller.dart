// class CartService {
//   static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   static final FirebaseAuth _auth = FirebaseAuth.instance;

//   // Get current user ID
//   static String? get currentUserId => _auth.currentUser?.uid;

//   // Add item to cart
//   static Future<bool> addToCart({
//     required Map<String, dynamic> product,
//     required int quantity,
//   }) async {
//     try {
//       if (currentUserId == null) {
//         throw Exception('User not authenticated');
//       }

//       final cartItem = {
//         'productId': product['id'] ?? product['productId'],
//         'name': product['name'],
//         'price': product['price_numeric'],
//         'imageUrl': product['imageUrl'] ?? product['image'],
//         'quantity': quantity,
//         'totalPrice': (product['price_numeric'] as double) * quantity,
//         'addedAt': FieldValue.serverTimestamp(),
//       };

//       // Check if item already exists in cart
//       final existingItem = await _firestore
//           .collection('users')
//           .doc(currentUserId)
//           .collection('cart')
//           .where('productId', isEqualTo: cartItem['productId'])
//           .get();

//       if (existingItem.docs.isNotEmpty) {
//         // Update existing item quantity
//         final docId = existingItem.docs.first.id;
//         final existingQuantity =
//             existingItem.docs.first.data()['quantity'] as int;
//         final newQuantity = existingQuantity + quantity;

//         await _firestore
//             .collection('users')
//             .doc(currentUserId)
//             .collection('cart')
//             .doc(docId)
//             .update({
//               'quantity': newQuantity,
//               'totalPrice': (product['price_numeric'] as double) * newQuantity,
//               'updatedAt': FieldValue.serverTimestamp(),
//             });
//       } else {
//         // Add new item to cart
//         await _firestore
//             .collection('users')
//             .doc(currentUserId)
//             .collection('cart')
//             .add(cartItem);
//       }

//       return true;
//     } catch (e) {
//       print('Error adding to cart: $e');
//       return false;
//     }
//   }

//   // Get cart items for current user
//   static Stream<QuerySnapshot> getCartItems() {
//     if (currentUserId == null) {
//       throw Exception('User not authenticated');
//     }

//     return _firestore
//         .collection('users')
//         .doc(currentUserId)
//         .collection('cart')
//         .orderBy('addedAt', descending: true)
//         .snapshots();
//   }

//   // Update cart item quantity
//   static Future<bool> updateCartItemQuantity({
//     required String cartItemId,
//     required int newQuantity,
//     required double pricePerUnit,
//   }) async {
//     try {
//       if (currentUserId == null) {
//         throw Exception('User not authenticated');
//       }

//       if (newQuantity <= 0) {
//         return removeFromCart(cartItemId);
//       }

//       await _firestore
//           .collection('users')
//           .doc(currentUserId)
//           .collection('cart')
//           .doc(cartItemId)
//           .update({
//             'quantity': newQuantity,
//             'totalPrice': pricePerUnit * newQuantity,
//             'updatedAt': FieldValue.serverTimestamp(),
//           });

//       return true;
//     } catch (e) {
//       print('Error updating cart item: $e');
//       return false;
//     }
//   }

//   // Remove item from cart
//   static Future<bool> removeFromCart(String cartItemId) async {
//     try {
//       if (currentUserId == null) {
//         throw Exception('User not authenticated');
//       }

//       await _firestore
//           .collection('users')
//           .doc(currentUserId)
//           .collection('cart')
//           .doc(cartItemId)
//           .delete();

//       return true;
//     } catch (e) {
//       print('Error removing from cart: $e');
//       return false;
//     }
//   }

//   // Clear entire cart
//   static Future<bool> clearCart() async {
//     try {
//       if (currentUserId == null) {
//         throw Exception('User not authenticated');
//       }

//       final cartItems = await _firestore
//           .collection('users')
//           .doc(currentUserId)
//           .collection('cart')
//           .get();

//       final batch = _firestore.batch();
//       for (final doc in cartItems.docs) {
//         batch.delete(doc.reference);
//       }
//       await batch.commit();

//       return true;
//     } catch (e) {
//       print('Error clearing cart: $e');
//       return false;
//     }
//   }

//   // Get cart total
//   static Future<double> getCartTotal() async {
//     try {
//       if (currentUserId == null) {
//         return 0.0;
//       }

//       final cartItems = await _firestore
//           .collection('users')
//           .doc(currentUserId)
//           .collection('cart')
//           .get();

//       double total = 0.0;
//       for (final doc in cartItems.docs) {
//         final data = doc.data();
//         total += (data['totalPrice'] as num).toDouble();
//       }

//       return total;
//     } catch (e) {
//       print('Error calculating cart total: $e');
//       return 0.0;
//     }
//   }

//   // Get cart item count
//   static Future<int> getCartItemCount() async {
//     try {
//       if (currentUserId == null) {
//         return 0;
//       }

//       final cartItems = await _firestore
//           .collection('users')
//           .doc(currentUserId)
//           .collection('cart')
//           .get();

//       int totalItems = 0;
//       for (final doc in cartItems.docs) {
//         final data = doc.data();
//         totalItems += (data['quantity'] as int);
//       }

//       return totalItems;
//     } catch (e) {
//       print('Error getting cart item count: $e');
//       return 0;
//     }
//   }
// }
