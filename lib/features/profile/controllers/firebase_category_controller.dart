import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> uploadVodkaProducts() async {
  print("🔄 Uploading Vodka products...");

  try {
    // Load JSON
    final jsonString = await rootBundle.loadString('assets/vodka.json');
    final Map<String, dynamic> jsonData = jsonDecode(jsonString);

    // Extract products list
    final List<dynamic> products = jsonData['products'];
    print("📦 Found ${products.length} products to upload");

    // Reference for "Vodka" category
    final categoryDocRef = FirebaseFirestore.instance
        .collection('categories')
        .doc('Vodka');

    // Create/update the category document
    await categoryDocRef.set({
      'name': 'Vodka',
      'created_at': FieldValue.serverTimestamp(),
    });
    print("📁 Category 'Vodka' created/updated");

    // Upload products inside "products" subcollection
    for (int i = 0; i < products.length; i++) {
      final product = products[i];

      // Create a clean document ID from the product name
      String documentId = _createDocumentId(product['name']);

      print(
        "📤 Uploading product ${i + 1}/${products.length}: ${product['name']} (ID: $documentId)",
      );

      await categoryDocRef.collection('products').doc(documentId).set({
        'product_id': product['product_id'], // Keep original ID as a field
        'name': product['name'],
        'price': product['price'],
        'price_numeric': product['price_numeric'],
        'image': product['image_url'],
        'product_url': product['product_url'],
        'rating': product['rating'],
        'reviews': product['reviews'],
        'created_at': FieldValue.serverTimestamp(),
      });
    }

    print("✅ All ${products.length} Vodka products uploaded successfully!");
  } catch (e, stackTrace) {
    print("❌ Error uploading products: $e");
    print("Stack trace: $stackTrace");
    rethrow;
  }
}

// Helper function to create Firebase-friendly document IDs from product names
String _createDocumentId(String productName) {
  if (productName.isEmpty) {
    return 'unnamed_product_${DateTime.now().millisecondsSinceEpoch}';
  }

  return productName
      .toLowerCase() // Convert to lowercase
      .trim() // Remove leading/trailing spaces
      .replaceAll(
        RegExp(r'[^\w\s-]'),
        '',
      ) // Remove special characters except spaces and hyphens
      .replaceAll(RegExp(r'\s+'), '_') // Replace spaces with underscores
      .replaceAll(
        RegExp(r'_+'),
        '_',
      ) // Replace multiple underscores with single
      .replaceAll(
        RegExp(r'^_+|_+$'),
        '',
      ); // Remove leading/trailing underscores
}

// Alternative version that creates shorter, more readable IDs
String _createShortDocumentId(String productName) {
  if (productName.isEmpty) {
    return 'product_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Split into words and take first few meaningful words
  List<String> words = productName
      .toLowerCase()
      .replaceAll(RegExp(r'[^\w\s]'), '')
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty && word.length > 2)
      .take(3) // Take first 3 meaningful words
      .toList();

  if (words.isEmpty) {
    return 'product_${DateTime.now().millisecondsSinceEpoch}';
  }

  return words.join('_');
}

// Batch upload version for better performance
Future<void> uploadVodkaProductsBatch() async {
  print("🔄 Uploading Vodka products (Batch mode)...");

  try {
    // Load JSON
    final jsonString = await rootBundle.loadString('assets/vodka.json');
    final Map<String, dynamic> jsonData = jsonDecode(jsonString);
    final List<dynamic> products = jsonData['products'];

    print("📦 Found ${products.length} products to upload");

    // Reference for "Vodka" category
    final categoryDocRef = FirebaseFirestore.instance
        .collection('categories')
        .doc('Vodka');

    // Create category first
    await categoryDocRef.set({
      'name': 'Vodka',
      'created_at': FieldValue.serverTimestamp(),
    });

    // Process in batches of 500 (Firestore limit)
    const int batchSize = 500;

    for (int i = 0; i < products.length; i += batchSize) {
      final batch = FirebaseFirestore.instance.batch();
      final endIndex = (i + batchSize < products.length)
          ? i + batchSize
          : products.length;

      print(
        "📤 Processing batch ${(i ~/ batchSize) + 1}: products ${i + 1} to $endIndex",
      );

      for (int j = i; j < endIndex; j++) {
        final product = products[j];
        final documentId = _createDocumentId(product['name']);

        final docRef = categoryDocRef.collection('products').doc(documentId);

        batch.set(docRef, {
          'product_id': product['product_id'],
          'name': product['name'],
          'price': product['price'],
          'price_numeric': product['price_numeric'],
          'image': product['image_url'],
          'product_url': product['product_url'],
          'rating': product['rating'],
          'reviews': product['reviews'],
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      print("✅ Batch ${(i ~/ batchSize) + 1} committed successfully");
    }

    print(
      "✅ All ${products.length} Vodka products uploaded successfully using batch!",
    );
  } catch (e, stackTrace) {
    print("❌ Error uploading products: $e");
    print("Stack trace: $stackTrace");
    rethrow;
  }
}
