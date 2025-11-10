import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'product_card.dart';

class CategoryProductScreen extends StatefulWidget {
  final String categoryName;
  final String? categoryId;

  const CategoryProductScreen({
    super.key,
    required this.categoryName,
    this.categoryId,
  });

  @override
  State<CategoryProductScreen> createState() => _CategoryProductScreenState();
}

class _CategoryProductScreenState extends State<CategoryProductScreen> {
  List<Map<String, dynamic>> products = [];
  bool isLoading = true;
  String searchQuery = '';
  List<Map<String, dynamic>> filteredProducts = [];

  @override
  void initState() {
    super.initState();
    _fetchCategoryProducts();
  }

  Future<void> _fetchCategoryProducts() async {
    try {
      setState(() {
        isLoading = true;
      });

      List<Map<String, dynamic>> fetchedProducts = [];

      if (widget.categoryName == 'All') {
        // Fetch all products from all categories
        final QuerySnapshot categoriesSnapshot = await FirebaseFirestore
            .instance
            .collection('categories')
            .get();

        for (var categoryDoc in categoriesSnapshot.docs) {
          String categoryName = categoryDoc.data() != null
              ? (categoryDoc.data() as Map<String, dynamic>)['name'] ??
                    categoryDoc.id
              : categoryDoc.id;

          final QuerySnapshot productsSnapshot = await FirebaseFirestore
              .instance
              .collection('categories')
              .doc(categoryDoc.id)
              .collection('products')
              .get();

          for (var productDoc in productsSnapshot.docs) {
            final productData = productDoc.data() as Map<String, dynamic>;
            fetchedProducts.add({
              'id': productDoc.id,
              'name': productData['name'] ?? 'Unknown Product',
              'price': (productData['price']),
              'image': productData['image'] ?? '',
              'description': productData['description'] ?? '',
              'category': categoryName,
            });
          }
        }
      } else {
        // Fetch products for specific category
        String categoryDocId = widget.categoryId ?? widget.categoryName;

        final QuerySnapshot productsSnapshot = await FirebaseFirestore.instance
            .collection('categories')
            .doc(categoryDocId)
            .collection('products')
            .get();

        for (var productDoc in productsSnapshot.docs) {
          final productData = productDoc.data() as Map<String, dynamic>;
          fetchedProducts.add({
            'id': productDoc.id,
            'name': productData['name'] ?? 'Unknown Product',
            'price': (productData['price']),
            'image': productData['image'] ?? '',

            'description': productData['description'] ?? '',
            'category': widget.categoryName,
          });
        }
      }

      setState(() {
        products = fetchedProducts;
        filteredProducts = fetchedProducts;
        isLoading = false;
      });

      print(
        'Fetched for category ${widget.categoryName} ${products} products'
        ' ',
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });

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

  void _filterProducts(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredProducts = products;
      } else {
        filteredProducts = products
            .where(
              (product) =>
                  product['name'].toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
  }

  void _sortProducts(String sortBy) {
    setState(() {
      switch (sortBy) {
        case 'name_asc':
          filteredProducts.sort((a, b) => a['name'].compareTo(b['name']));
          break;
        case 'name_desc':
          filteredProducts.sort((a, b) => b['name'].compareTo(a['name']));
          break;
        case 'price_asc':
          filteredProducts.sort((a, b) => a['price'].compareTo(b['price']));
          break;
        case 'price_desc':
          filteredProducts.sort((a, b) => b['price'].compareTo(a['price']));
          break;
      }
    });
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort by',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildSortOption('Name (A-Z)', 'name_asc'),
            _buildSortOption('Name (Z-A)', 'name_desc'),
            _buildSortOption('Price (Low to High)', 'price_asc'),
            _buildSortOption('Price (High to Low)', 'price_desc'),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String title, String sortBy) {
    return ListTile(
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        _sortProducts(sortBy);
      },
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          widget.categoryName,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.sort), onPressed: _showSortOptions),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchCategoryProducts,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              onChanged: _filterProducts,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _filterProducts('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),

          // Products Count
          if (!isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    '${filteredProducts.length} products found',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                  const Spacer(),
                  if (searchQuery.isNotEmpty)
                    Text(
                      'for "$searchQuery"',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Products Grid
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredProducts.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _fetchCategoryProducts,
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.55,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        return ProductCard(product: product);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            searchQuery.isNotEmpty
                ? Icons.search_off
                : Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            searchQuery.isNotEmpty
                ? 'No products found for "$searchQuery"'
                : 'No products available',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            searchQuery.isNotEmpty
                ? 'Try adjusting your search terms'
                : 'Products will appear here when added',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (searchQuery.isNotEmpty)
            ElevatedButton(
              onPressed: () => _filterProducts(''),
              child: const Text('Clear Search'),
            )
          else
            ElevatedButton(
              onPressed: _fetchCategoryProducts,
              child: const Text('Refresh'),
            ),
        ],
      ),
    );
  }
}
