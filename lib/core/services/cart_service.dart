// Cart Service
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // Add item to cart
  Future<bool> addToCart({
    required Map<String, dynamic> product,
    required int quantity,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final cartItem = {
        'productId': product['id'] ?? product['productId'],
        'name': product['name'],
        'price': product['price_numeric'],
        'imageUrl': product['imageUrl'] ?? product['image'],
        'quantity': quantity,
        'totalPrice': (product['price_numeric'] as double) * quantity,
        'addedAt': FieldValue.serverTimestamp(),
      };

      // Check if item already exists in cart
      final existingItem = await _db
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .where('productId', isEqualTo: cartItem['productId'])
          .get();

      if (existingItem.docs.isNotEmpty) {
        // Update existing item quantity
        final docId = existingItem.docs.first.id;
        final existingQuantity =
            existingItem.docs.first.data()['quantity'] as int;
        final newQuantity = existingQuantity + quantity;

        await _db
            .collection('users')
            .doc(currentUserId)
            .collection('cart')
            .doc(docId)
            .update({
              'quantity': newQuantity,
              'totalPrice': (product['price_numeric'] as double) * newQuantity,
              'updatedAt': FieldValue.serverTimestamp(),
            });
      } else {
        // Add new item to cart
        await _db
            .collection('users')
            .doc(currentUserId)
            .collection('cart')
            .add(cartItem);
      }

      return true;
    } catch (e) {
      print('Error adding to cart: $e');
      return false;
    }
  }

  // Get cart items
  Future<List<Map<String, dynamic>>> getCartItems() async {
    if (currentUserId == null) {
      return [];
    }

    final snapshot = await _db
        .collection('users')
        .doc(currentUserId)
        .collection('cart')
        .orderBy('addedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id; // Add document ID for updates/deletes
      return data;
    }).toList();
  }

  // Get cart items stream for real-time updates
  Stream<List<Map<String, dynamic>>> getCartItemsStream() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    return _db
        .collection('users')
        .doc(currentUserId)
        .collection('cart')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList(),
        );
  }

  // Update cart item quantity
  Future<bool> updateCartItemQuantity({
    required String cartItemId,
    required int newQuantity,
    required double pricePerUnit,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      if (newQuantity <= 0) {
        return removeFromCart(cartItemId);
      }

      await _db
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .doc(cartItemId)
          .update({
            'quantity': newQuantity,
            'totalPrice': pricePerUnit * newQuantity,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      return true;
    } catch (e) {
      print('Error updating cart item: $e');
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeFromCart(String cartItemId) async {
    try {
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      await _db
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .doc(cartItemId)
          .delete();

      return true;
    } catch (e) {
      print('Error removing from cart: $e');
      return false;
    }
  }

  // Clear entire cart
  Future<bool> clearCart() async {
    try {
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final cartItems = await _db
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .get();

      final batch = _db.batch();
      for (final doc in cartItems.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      return true;
    } catch (e) {
      print('Error clearing cart: $e');
      return false;
    }
  }

  // Get cart total
  Future<double> getCartTotal() async {
    try {
      if (currentUserId == null) {
        return 0.0;
      }

      final cartItems = await _db
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .get();

      double total = 0.0;
      for (final doc in cartItems.docs) {
        final data = doc.data();
        total += (data['totalPrice'] as num).toDouble();
      }
      print("Total Price: $total");
      return total;
    } catch (e) {
      print('Error calculating cart total: $e');
      return 0.0;
    }
  }

  // Get cart item count
  Future<int> getCartItemCount() async {
    try {
      if (currentUserId == null) {
        return 0;
      }

      final cartItems = await _db
          .collection('users')
          .doc(currentUserId)
          .collection('cart')
          .get();

      int totalItems = 0;
      for (final doc in cartItems.docs) {
        final data = doc.data();
        totalItems += (data['quantity'] as int);
      }

      return totalItems;
    } catch (e) {
      print('Error getting cart item count: $e');
      return 0;
    }
  }
}

// Riverpod Providers
final cartServiceProvider = Provider<CartService>((ref) => CartService());

// Cart items provider (future)
final cartItemsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final cartService = ref.read(cartServiceProvider);
  return await cartService.getCartItems();
});

// Cart items stream provider (for real-time updates)
final cartItemsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  final cartService = ref.read(cartServiceProvider);
  return cartService.getCartItemsStream();
});

// Cart total provider
final cartTotalProvider = FutureProvider<double>((ref) async {
  final cartService = ref.read(cartServiceProvider);
  return await cartService.getCartTotal();
});

// Cart item count provider
final cartItemCountProvider = FutureProvider<int>((ref) async {
  final cartService = ref.read(cartServiceProvider);
  return await cartService.getCartItemCount();
});

// State notifier for cart operations
class CartNotifier
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final CartService _cartService;

  CartNotifier(this._cartService) : super(const AsyncValue.loading()) {
    _loadCartItems();
    _cartService.getCartTotal();
  }

  Future<void> _loadCartItems() async {
    try {
      final items = await _cartService.getCartItems();
      state = AsyncValue.data(items);
      await _cartService.getCartTotal();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<bool> addToCart(Map<String, dynamic> product, int quantity) async {
    final success = await _cartService.addToCart(
      product: product,
      quantity: quantity,
    );

    await _cartService.getCartTotal();

    if (success) {
      _loadCartItems(); // Refresh cart items
    }

    return success;
  }

  Future<bool> updateQuantity(
    String cartItemId,
    int newQuantity,
    double pricePerUnit,
  ) async {
    final success = await _cartService.updateCartItemQuantity(
      cartItemId: cartItemId,
      newQuantity: newQuantity,
      pricePerUnit: pricePerUnit,
    );
    await _cartService.getCartTotal();

    if (success) {
      _loadCartItems(); // Refresh cart items
    }

    return success;
  }

  Future<bool> removeItem(String cartItemId) async {
    final success = await _cartService.removeFromCart(cartItemId);
    await _cartService.getCartTotal();

    if (success) {
      _loadCartItems(); // Refresh cart items
    }

    return success;
  }

  Future<bool> clearCart() async {
    final success = await _cartService.clearCart();
    await _cartService.getCartTotal();

    if (success) {
      _loadCartItems(); // Refresh cart items
    }

    return success;
  }
}

// Cart notifier provider
final cartNotifierProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<List<Map<String, dynamic>>>>(
      (ref) {
        final cartService = ref.read(cartServiceProvider);
        return CartNotifier(cartService);
      },
    );
