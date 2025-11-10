import 'package:aaila/core/widgets/custom_button.dart';
import 'package:aaila/features/cart/view/cart_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'category_product_screen.dart';
import 'product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';
  List<String> categories = ['All'];
  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> filteredProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProductsFromFirestore();
    // Fetch Firebase token
    FirebaseMessaging.instance.getToken().then((token) {
      if (token != null) {
        debugPrint("Firebase Token: $token");
      } else {
        debugPrint("Failed to fetch Firebase Token");
      }
    });
  }

  Future<void> _fetchProductsFromFirestore() async {
    try {
      setState(() {
        isLoading = true;
      });

      // Fetch categories from Firestore
      final QuerySnapshot categoriesSnapshot = await FirebaseFirestore.instance
          .collection('categories')
          .get();

      List<Map<String, dynamic>> fetchedProducts = [];
      Set<String> fetchedCategories = {'All'};

      // Loop through each category
      for (var categoryDoc in categoriesSnapshot.docs) {
        String categoryName = categoryDoc.data() != null
            ? (categoryDoc.data() as Map<String, dynamic>)['name'] ??
                  categoryDoc.id
            : categoryDoc.id;

        fetchedCategories.add(categoryName);

        // Fetch products for this category
        final QuerySnapshot productsSnapshot = await FirebaseFirestore.instance
            .collection('categories')
            .doc(categoryDoc.id)
            .collection('products')
            .get();

        // Convert products to our format
        for (var productDoc in productsSnapshot.docs) {
          final productData = productDoc.data() as Map<String, dynamic>;

          // Ensure price is always stored as string
          String priceValue = "";
          if (productData['price'] != null) {
            // Convert price to string regardless of its original type
            priceValue = productData['price'].toString();
          }

          fetchedProducts.add({
            'id': productDoc.id,
            'name': productData['name'] ?? 'Unknown Product',
            'price_numeric': productData['price_numeric'],
            'price': priceValue,
            'image': productData['image'] ?? '',
            'description': productData['description'] ?? '',
            'category': categoryName,
          });
        }
      }

      setState(() {
        categories = fetchedCategories.toList();
        allProducts = fetchedProducts;
        filteredProducts = fetchedProducts;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load products: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterProductsByCategory(String category) {
    setState(() {
      selectedCategory = category;
      if (category == 'All') {
        filteredProducts = allProducts;
      } else {
        filteredProducts = allProducts
            .where((product) => product['category'] == category)
            .toList();
      }
    });
  }

  // Get popular products (you can modify this logic based on your needs)
  List<Map<String, dynamic>> get popularProducts {
    // Shuffle the products to make the selection random
    var popular = List<Map<String, dynamic>>.from(allProducts);
    popular.shuffle();
    return popular.take(6).toList();
  }

  // Get most sold products (you can modify this logic based on your needs)
  List<Map<String, dynamic>> get mostSoldProducts {
    // For now, just return random products. In real app, you'd have sales data
    return allProducts.take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Row(
          children: [
            SizedBox(width: 10),

            Image.asset("assets/icon.png", height: 30),
            SizedBox(width: 10),
            Text(
              "Aaila",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.shopping_bag_rounded,
              color: Theme.of(context).iconTheme.color,
            ),
            onPressed: () {
              // Navigate to cart screen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CartScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: Theme.of(context).iconTheme.color),
            onPressed: _fetchProductsFromFirestore,
          ),

          const SizedBox(width: 16),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchProductsFromFirestore,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: ListView(
                  children: [
                    const SizedBox(height: 10),

                    // 🌟 Banner
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 160,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.grey[850]
                              : const Color(0xFFFAE5D3),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Premium Aaila",
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Order your local favorite in a click.",
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  CustomButton(
                                    label: "  Order Now  ",
                                    onPressed: () {},
                                    height: 36,
                                    isDisabled: false,
                                    labelStyle: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                "https://i.pinimg.com/736x/1b/b3/69/1bb36953e762dd3397cd1eae8546c25f.jpg",
                                height: 100,
                                width: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // 📁 Categories
                    Text(
                      "Categories",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final isSelected = cat == selectedCategory;
                          return GestureDetector(
                            onTap: () {
                              // Navigate to category screen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CategoryProductScreen(
                                    categoryName: cat,
                                    categoryId: cat == 'All' ? null : cat,
                                  ),
                                ),
                              );
                            },
                            child: Chip(
                              label: Text(cat),
                              backgroundColor: isSelected
                                  ? Colors.redAccent
                                  : isDark
                                  ? Colors.grey[700]
                                  : Colors.grey.shade200,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.color,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 🔥 Most Sold
                    if (mostSoldProducts.isNotEmpty) ...[
                      Row(
                        children: [
                          Text(
                            "Most Sold",
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          5.horizontalSpace,
                          const Icon(
                            Icons.local_fire_department,
                            size: 22,
                            color: Colors.deepOrange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 180,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(),
                          itemCount: mostSoldProducts.length,
                          itemBuilder: (context, index) {
                            final product = mostSoldProducts[index];
                            return ProductCardSmall(product: product);
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // ⭐ Popular
                    if (popularProducts.isNotEmpty) ...[
                      Row(
                        children: [
                          Text(
                            "Popular",
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          5.horizontalSpace,
                          const Icon(Icons.star, size: 20, color: Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 180,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(),
                          itemCount: popularProducts.length,
                          itemBuilder: (context, index) {
                            final product = popularProducts[index];
                            return ProductCardSmall(product: product);
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // 📦 All Products (based on selected category)
                    if (filteredProducts.isNotEmpty) ...[
                      Text(
                        selectedCategory == 'All'
                            ? "All Products"
                            : selectedCategory,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.6,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return ProductCard(product: product);
                        },
                      ),
                    ],

                    // Show message when no products found
                    if (filteredProducts.isEmpty && !isLoading) ...[
                      const SizedBox(height: 50),
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No products found",
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              selectedCategory == 'All'
                                  ? "Try refreshing the page"
                                  : "Try selecting a different category",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 80), // Bottom padding
                  ],
                ),
              ),
            ),
    );
  }
}
