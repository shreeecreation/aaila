import 'package:aaila/config/app_colors.dart';
import 'package:aaila/core/services/order_history_service.dart';
import 'package:aaila/features/home/controller/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/cart_service.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _locationController = TextEditingController();
  final _feedbackController = TextEditingController();

  bool _isProcessingOrder = false;

  double allCartTotal = 0.0;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _locationController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _preFillUserData();
  }

  Future<void> _processWhatsAppOrder() async {
    try {
      if (!_formKey.currentState!.validate()) {
        return;
      }

      setState(() {
        _isProcessingOrder = true;
      });

      try {
        final cartItems = ref.read(cartItemsStreamProvider).value ?? [];
        final cartTotal = ref.read(cartTotalProvider).value ?? 0.0;

        if (cartItems.isEmpty) {
          _showSnackBar('Your cart is empty!', Colors.red);
          return;
        }

        // Create order summary
        String orderMessage = _createOrderMessage(cartItems, cartTotal);
        OrderHistoryService().createOrder(
          totalAmount: cartTotal,
          items: cartItems,
        );
            await NotificationService().sendWhatsAppOrderNotification(
      title: 'Thank you for ordering !',
      message: 'You order is pending ',
      phoneNumber: _phoneController.text,
      orderId: '',
    );

        await _launchWhatsApp(orderMessage).then((v) {
          CartService().clearCart();
          Navigator.pop(context);
        });

        // Launch WhatsApp
      } catch (e) {
        _showSnackBar('Error processing order: $e', Colors.red);
      } finally {
        setState(() {
          _isProcessingOrder = false;
        });
      }
    } catch (e) {
      print('Error in _processWhatsAppOrder: $e');
    }
  }

  void _preFillUserData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Pre-fill name if available
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        _nameController.text = user.displayName!;
      }
      // Pre-fill phone number if available
      if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
        _phoneController.text = user.phoneNumber!;
      }
    } else {
      // Show snackbar if user is not logged in
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSnackBar(
          'No user logged in. Please fill in details manually.',
          Colors.orange,
        );
      });
    }
  }

  String _createOrderMessage(
    List<Map<String, dynamic>> cartItems,
    double total,
  ) {
    String message = "🛒 *New Order*\n\n";

    // Customer Details
    message += "👤 *Customer Details:*\n";
    message += "Name: ${_nameController.text}\n";
    message += "Phone: ${_phoneController.text}\n";
    message += "Address: ${_addressController.text}\n";
    if (_locationController.text.isNotEmpty) {
      message += "Location: ${_locationController.text}\n";
    }
    message += "\n";

    // Order Items
    message += "📦 *Order Items:*\n";
    for (int i = 0; i < cartItems.length; i++) {
      final item = cartItems[i];
      message += "${i + 1}. ${item['name']}\n";
      message += "   Qty: ${item['quantity']} × Rs. ${item['price']}\n";
      message += "   Subtotal: Rs. ${item['totalPrice']}\n\n";
    }

    // Total
    message += "💰 *Total Amount: Rs. ${(total + 100).toStringAsFixed(0)}*\n\n";

    // Feedback
    if (_feedbackController.text.isNotEmpty) {
      message += "💬 *Special Instructions:*\n${_feedbackController.text}\n\n";
    }

    message += "Thank you for your order! 🙏";

    return message;
  }

  Future<void> _launchWhatsApp(String message) async {
    const String businessNumber = "+977-9808901365"; // no +

    final Uri whatsappUri = Uri.parse(
      "whatsapp://send?phone=$businessNumber&text=${Uri.encodeComponent(message)}",
    );

    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      // fallback if not available
      final Uri fallbackUri = Uri.parse(
        "https://wa.me/$businessNumber?text=${Uri.encodeComponent(message)}",
      );
      if (await canLaunchUrl(fallbackUri)) {
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint("❌ Could not launch WhatsApp or open browser fallback");
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartItemsStreamProvider);
    final cartTotal = ref.watch(cartTotalProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Checkout',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Section
                    _buildOrderSummary(cartItems, cartTotal),
                    SizedBox(height: 32),

                    // Customer Details Section
                    _buildSectionTitle('Customer Details'),
                    SizedBox(height: 16),
                    _buildCustomerDetailsForm(),
                    SizedBox(height: 32),

                    // Location Section
                    _buildSectionTitle('Delivery Location'),
                    SizedBox(height: 16),
                    _buildLocationSection(),
                    SizedBox(height: 32),

                    // Feedback Section
                    _buildSectionTitle('Special Instructions (Optional)'),
                    SizedBox(height: 16),
                    _buildFeedbackSection(),
                    SizedBox(height: 100), // Space for bottom button
                  ],
                ),
              ),
            ),

            // Bottom Order Button
            _buildBottomOrderSection(cartTotal, cartItems),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(
    AsyncValue<List<Map<String, dynamic>>> cartItems,
    AsyncValue<double> cartTotal,
  ) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_outlined, color: Colors.grey[400], size: 20),
              SizedBox(width: 8),
              Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          cartItems.when(
            data: (items) => Column(
              children: [
                ...items
                    .take(3)
                    .map(
                      (item) => Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.grey[800],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: item['imageUrl'] != null
                                    ? Image.network(
                                        item['imageUrl'],
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return Icon(
                                                Icons.image,
                                                size: 20,
                                                color: Colors.grey[600],
                                              );
                                            },
                                      )
                                    : Icon(
                                        Icons.image,
                                        size: 20,
                                        color: Colors.grey[600],
                                      ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'],
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${item['quantity']} × Rs. ${item['price']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Rs. ${item['totalPrice']}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                if (items.length > 3) ...[
                  SizedBox(height: 8),
                  GestureDetector(
                    // onTap: () => Navigator.pop(), // Go back to cart
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'View all ${items.length} items',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[400],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 12,
                            color: Colors.blue[400],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (items.isNotEmpty) ...[
                  Divider(height: 24, color: Colors.grey[700]),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      cartItems.when(
                        data: (total) => Text(
                          total
                              .map((e) => e['totalPrice'])
                              .reduce((value, element) => value + element)
                              .toString(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.green[400],
                          ),
                        ),
                        loading: () => Container(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        error: (_, __) =>
                            Text('Error', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            loading: () => Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
            error: (_, __) => Center(
              child: Text(
                'Error loading cart items',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildCustomerDetailsForm() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
          ),
          SizedBox(height: 16),
          _buildTextField(
            controller: _phoneController,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your phone number';
              }
              if (value.length < 10) {
                return 'Please enter a valid phone number';
              }
              return null;
            },
          ),
          SizedBox(height: 16),
          _buildTextField(
            controller: _addressController,
            label: 'Delivery Address',
            icon: Icons.home_outlined,
            maxLines: 3,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your delivery address';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTextField(
            controller: _locationController,
            label: 'Live Location URL (Optional)',
            icon: Icons.location_on_outlined,
            maxLines: 2,
            hintText: 'Paste Google Maps link or describe exact location',
          ),
          SizedBox(height: 16),
          // New button to get current location
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _getCurrentLocation,
              icon: Icon(Icons.my_location, color: Colors.white, size: 20),
              label: Text(
                'Get Current Location',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: _buildTextField(
        controller: _feedbackController,
        label: 'Special Instructions',
        icon: Icons.note_outlined,
        maxLines: 4,
        hintText: 'Any special requests, delivery notes, or preferences...',
        isRequired: false,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: 16, color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.grey[400]),
        labelStyle: TextStyle(
          color: Colors.grey[400],
          fontWeight: FontWeight.w500,
        ),
        hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[700]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[700]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[400]!),
        ),
        filled: true,
        fillColor: Colors.grey[800],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildBottomOrderSection(
    AsyncValue<double> cartTotal,
    AsyncValue<List<Map<String, dynamic>>> cartItems,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 32),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount With Delivery',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w500,
                ),
              ),
              cartItems.when(
                data: (total) => Text(
                  (total
                              .map((e) => e['totalPrice'])
                              .reduce((value, element) => value + element) +
                          100)
                      .toString(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.green[400],
                  ),
                ),
                loading: () => Container(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (_, __) =>
                    Text('Error', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
          SizedBox(height: 20),

          // WhatsApp Order Button
          Container(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isProcessingOrder ? null : _processWhatsAppOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF25D366), // WhatsApp green
                foregroundColor: Colors.white,
                elevation: 0,
                disabledBackgroundColor: Colors.grey[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isProcessingOrder
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'Order via WhatsApp',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          SizedBox(height: 12),

          Text(
            'Your order details will be sent via WhatsApp',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1️⃣ Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar(
        'Location services are disabled. Please enable them in settings.',
        Colors.orange,
      );
      await Geolocator.openLocationSettings();
      return; // Cannot proceed if services are off
    }

    // 2️⃣ Check permission status
    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnackBar('Location permissions are denied.', Colors.red);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showSnackBar(
        'Location permissions are permanently denied. Please enable them in settings.',
        Colors.red,
      );
      return;
    }

    // 3️⃣ Get current position
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Generate Google Maps URL
      String mapsUrl =
          'https://maps.google.com/?q=${position.latitude},${position.longitude}';

      // Pre-fill the location controller
      _locationController.text = mapsUrl;

      _showSnackBar(
        'Current location added! You can edit the URL if needed.',
        Colors.green,
      );
    } catch (e) {
      _showSnackBar('Error getting location: $e', Colors.red);
    }
  }
}
