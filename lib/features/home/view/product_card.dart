import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/view/cart_screen.dart';
import 'product_detail_screen.dart';

// Cart Provider
final cartNotifierProvider =
    NotifierProvider<CartNotifier, List<Map<String, dynamic>>>(
      () => CartNotifier(),
    );

class CartNotifier extends Notifier<List<Map<String, dynamic>>> {
  @override
  List<Map<String, dynamic>> build() => [];

  Future<bool> addToCart(Map<String, dynamic> product, int quantity) async {
    try {
      // Simulate async operation
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if item already exists in cart
      final existingIndex = state.indexWhere(
        (item) => item['id'] == product['id'],
      );

      if (existingIndex != -1) {
        // Update existing item quantity
        final updatedCart = [...state];
        updatedCart[existingIndex]['quantity'] += quantity;
        updatedCart[existingIndex]['totalPrice'] =
            updatedCart[existingIndex]['price'] *
            updatedCart[existingIndex]['quantity'];
        state = updatedCart;
      } else {
        // Add new item
        final item = {
          'id': product['id'],
          'name': product['name'],
          'price': product['price'],
          'quantity': quantity,
          'totalPrice':
              (product['price'] is String
                  ? double.tryParse(product['price']) ?? 0.0
                  : product['price']) *
              quantity,
          'imageUrl': product['image'],
        };
        state = [...state, item];
      }
      return true;
    } catch (e) {
      debugPrint('Error adding to cart: $e');
      return false;
    }
  }
}

// Regular product card for grid view
class ProductCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> product;

  const ProductCard({super.key, required this.product});

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard>
    with TickerProviderStateMixin {
  bool isAddingToCart = false;
  late AnimationController _animationController;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => _showProductDetails(context),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: Container(
                  width: double.infinity,
                  color: Colors.grey[100],
                  child: _buildProductImage(),
                ),
              ),
            ),

            // Product Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Product Name
                  Text(
                    widget.product['name']?.toString() ?? 'Unknown Product',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Category
                  if (widget.product['category'] != null) ...[
                    Text(
                      widget.product['category'].toString(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Price and Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          _formatPrice(widget.product['price']),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                        ),
                      ),

                      // Add to Cart Button
                      _buildAddToCartButton(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    final imageUrl = widget.product['image']?.toString() ?? '';
    final fullImageUrl = imageUrl.startsWith('http')
        ? imageUrl
        : "https:$imageUrl";

    return Image.network(
      fullImageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
    );
  }

  Widget _buildAddToCartButton() {
    return GestureDetector(
      onTap: isAddingToCart ? null : () => _addToCart(context),
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 - (_animationController.value * 0.1),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isAddingToCart ? Colors.grey : Colors.redAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isAddingToCart
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.add, color: Colors.white, size: 18),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.local_drink, size: 50, color: Colors.grey),
      ),
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null) return 'Rs. 0.00';

    if (price is String) {
      // Try to parse string price
      final parsedPrice = double.tryParse(
        price.replaceAll(RegExp(r'[^\d.]'), ''),
      );
      return parsedPrice != null
          ? 'Rs. ${parsedPrice.toStringAsFixed(2)}'
          : price;
    }

    if (price is num) {
      return 'Rs. ${price.toStringAsFixed(2)}';
    }

    return price.toString();
  }

  void _showProductDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductDetailsBottomSheet(product: widget.product),
    );
  }

  Future<void> _addToCart(BuildContext context) async {
    try {
      // Check if user is logged in
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        _showLoginPrompt(context);
        return;
      }

      setState(() {
        isAddingToCart = true;
      });

      // Animate button
      await _animationController.forward();
      await _animationController.reverse();

      // Add to cart
      final success = await ref
          .read(cartNotifierProvider.notifier)
          .addToCart(widget.product, quantity);

      if (mounted) {
        setState(() {
          isAddingToCart = false;
        });

        if (success) {
          _showSuccessMessage(context);
        } else {
          Navigator.pop(context);
          _showErrorMessage(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isAddingToCart = false;
        });
        _showErrorMessage(context);
        debugPrint('Error in _addToCart: $e');
      }
    }
  }

  void _showLoginPrompt(BuildContext context) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.warning, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Please log in to add items to cart',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
        // action: SnackBarAction(
        //   label: 'LOGIN',
        //   textColor: Colors.white,
        //   onPressed: () {
        //     Navigator.pushNamed(context, '/login');
        //   },
        // ),
      ),
    );
  }

  void _showSuccessMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${widget.product['name'] ?? 'Product'} added to cart!',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CartScreen()),
            );
          },
        ),
      ),
    );
  }

  void _showErrorMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Failed to add item to cart. Please try again.',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }
}

// Product Details Bottom Sheet
class ProductDetailsBottomSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailsBottomSheet({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsBottomSheet> createState() =>
      _ProductDetailsBottomSheetState();
}

class _ProductDetailsBottomSheetState
    extends ConsumerState<ProductDetailsBottomSheet> {
  bool isAddingToCart = false;
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  Center(child: _buildProductImage()),
                  const SizedBox(height: 20),

                  // Product Name
                  Text(
                    widget.product['name']?.toString() ?? 'Unknown Product',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Category
                  if (widget.product['category'] != null) ...[
                    Text(
                      widget.product['category'].toString(),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Price
                  Text(
                    _formatPrice(widget.product['price']),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quantity Selector
                  _buildQuantitySelector(),
                  const SizedBox(height: 16),

                  // Description
                  if (widget.product['description'] != null &&
                      widget.product['description'].toString().isNotEmpty) ...[
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.product['description'].toString(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],

                  const Spacer(),

                  // Add to Cart Button
                  _buildAddToCartButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage() {
    final imageUrl = widget.product['image']?.toString() ?? '';
    final fullImageUrl = imageUrl.startsWith('http')
        ? imageUrl
        : "https:$imageUrl";

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 200,
        width: 200,
        color: Colors.grey[100],
        child: Image.network(
          fullImageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildPlaceholderImage(),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return Row(
      children: [
        Text(
          'Quantity:',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 16),
        Row(
          children: [
            IconButton(
              onPressed: quantity > 1 ? () => setState(() => quantity--) : null,
              icon: const Icon(Icons.remove),
              style: IconButton.styleFrom(
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black,
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                quantity.toString(),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => quantity++),
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddToCartButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isAddingToCart ? null : _addToCart,
        style: ElevatedButton.styleFrom(
          backgroundColor: isAddingToCart ? Colors.grey : Colors.redAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isAddingToCart
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text('Adding...'),
                ],
              )
            : Text(
                'Add $quantity to Cart',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.local_drink, size: 60, color: Colors.grey),
      ),
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null) return 'Rs. 0.00';

    if (price is String) {
      final parsedPrice = double.tryParse(
        price.replaceAll(RegExp(r'[^\d.]'), ''),
      );
      return parsedPrice != null
          ? 'Rs. ${parsedPrice.toStringAsFixed(2)}'
          : price;
    }

    if (price is num) {
      return 'Rs. ${price.toStringAsFixed(2)}';
    }

    return price.toString();
  }

  Future<void> _addToCart() async {
    try {
      // Check if user is logged in
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        Navigator.pop(context); // Close bottom sheet first
        _showLoginPrompt();
        return;
      }

      setState(() {
        isAddingToCart = true;
      });

      // Add to cart
      final success = await ref
          .read(cartNotifierProvider.notifier)
          .addToCart(widget.product, quantity);

      if (mounted) {
        setState(() {
          isAddingToCart = false;
        });

        Navigator.pop(context); // Close bottom sheet first

        if (success) {
          _showSuccessMessage();
        } else {
          _showErrorMessage();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isAddingToCart = false;
        });
        Navigator.pop(context); // Close bottom sheet first
        _showErrorMessage();
        debugPrint('Error in _addToCart: $e');
      }
    }
  }

  void _showLoginPrompt() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.warning, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Please log in to add items to cart',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'LOGIN',
          textColor: Colors.white,
          onPressed: () {
            Navigator.pushNamed(context, '/login');
          },
        ),
      ),
    );
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${widget.product['name'] ?? 'Product'} (${quantity}x) added to cart!',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: Colors.white,
          onPressed: () {
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(builder: (context) => CartScreen()),
            // );
          },
        ),
      ),
    );
  }

  void _showErrorMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Failed to add item to cart. Please try again.',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }
}

// Small product card for horizontal lists
class ProductCardSmall extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductCardSmall({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: Container(
                height: 100,
                width: double.infinity,
                color: Colors.grey[100],
                child: _buildProductImage(),
              ),
            ),

            // Product Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Product Name
                    Text(
                      product['name']?.toString() ?? 'Unknown Product',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Price
                    Text(
                      _formatPrice(product['price']),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    final imageUrl = product['image']?.toString() ?? '';
    final fullImageUrl = imageUrl.startsWith('http')
        ? imageUrl
        : "https:$imageUrl";

    return Image.network(
      fullImageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.local_drink, size: 40, color: Colors.grey),
      ),
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null) return 'Rs. 0.00';

    if (price is String) {
      final parsedPrice = double.tryParse(
        price.replaceAll(RegExp(r'[^\d.]'), ''),
      );
      return parsedPrice != null
          ? 'Rs. ${parsedPrice.toStringAsFixed(2)}'
          : price;
    }

    if (price is num) {
      return 'Rs. ${price.toStringAsFixed(2)}';
    }

    return price.toString();
  }
}
