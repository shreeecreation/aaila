import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  final _db = FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> getProductsByCategory(
    String categoryId,
  ) async {
    final snapshot = await _db
        .collection('products')
        .where('categoryId', isEqualTo: categoryId)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<void> updateProductPrice(String productId, double newPrice) async {
    await _db.collection('products').doc(productId).update({'price': newPrice});
  }
}
