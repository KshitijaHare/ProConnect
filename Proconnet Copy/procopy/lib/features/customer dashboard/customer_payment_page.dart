import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerPaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CustomerPaymentPage({required this.cartItems, super.key});

  @override
  State<CustomerPaymentPage> createState() => _CustomerPaymentPageState();
}

class _CustomerPaymentPageState extends State<CustomerPaymentPage> {
  Razorpay? _razorpay;
  String? paymentMethod;
  int totalPrice = 0;

  @override
  void initState() {
    super.initState();

    _razorpay = Razorpay();
    _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _calculateTotal();
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  void _calculateTotal() {
    totalPrice = widget.cartItems.fold(0, (sum, item) {
      final price = item['price'] ?? 0;
      final qty = item['qty'] ?? item['quantity'] ?? 1;

      final priceNum = (price is num) ? price : 0;
      final qtyNum = (qty is num) ? qty : 1;

      return sum + (priceNum * qtyNum).toInt();
    });
  }

  Future<void> _saveOrder(String paymentStatus) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await firestore.collection('orders').add({
      'items': widget.cartItems,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await prefs.remove('cartItems');
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await _saveOrder("Success");

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Payment Successful"),
            content: Text("Payment ID: ${response.paymentId}"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    await _saveOrder("Failed");

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Payment Failed"),
            content: Text("Error: ${response.message}"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("External Wallet Selected: ${response.walletName}"),
      ),
    );
  }

  void _openRazorpayCheckout() {
    var options = {
      'key': 'rzp_test_RbCHbE3cGz1KoL', // Replace with your Razorpay key
      'amount': totalPrice * 100,
      'name': 'Incense Shop',
      'description': 'Purchase Items',
      'prefill': {'contact': '9999999999', 'email': 'demo@email.com'},
      'external': {
        'wallets': ['paytm'],
      },
    };

    try {
      _razorpay?.open(options);
    } catch (e) {
      print(e);
    }
  }

  Future<void> _launchPhonePeUPI() async {
    final upiUrl =
        'upi://pay?pa=your-vpa@okaxis&pn=Incense%20Shop&am=$totalPrice&cu=INR&tn=Incense%20Payment';

    final phonePeIntent =
        'intent://pay?pa=your-vpa@okaxis&pn=Incense%20Shop&am=$totalPrice&cu=INR&tn=Incense%20Payment#Intent;package=com.phonepe.app;scheme=upi;end';

    if (await canLaunchUrl(Uri.parse(phonePeIntent))) {
      await launchUrl(Uri.parse(phonePeIntent));
    } else if (await canLaunchUrl(Uri.parse(upiUrl))) {
      await launchUrl(Uri.parse(upiUrl));
    } else {
      showDialog(
        context: context,
        builder:
            (_) => AlertDialog(
              title: const Text('PhonePe not found'),
              content: const Text(
                'Please install PhonePe to proceed with UPI payment.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
      );
    }
  }

  void _proceedPayment() {
    if (paymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select payment method')),
      );
      return;
    }

    switch (paymentMethod) {
      case 'Cash On Delivery':
        _saveOrder("Pending");
        showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text('Order Placed'),
                content: const Text('You chose Cash On Delivery.'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
        );
        break;
      case 'Card Payment':
        _openRazorpayCheckout();
        break;
      case 'UPI Payment':
        _launchPhonePeUPI();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    log("CART ITEMS IN SCREEn: ${widget.cartItems.length}");
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review & Pay'),
        backgroundColor: Colors.cyan,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Your Cart Items:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: widget.cartItems.length,
                itemBuilder: (context, index) {
                  final item = widget.cartItems[index];

                  // Unified keys for product info
                  final name =
                      item['title'] ?? item['name'] ?? 'Unnamed Product';
                  final price = (item['price'] ?? 0) as num;
                  final qty = (item['qty'] ?? item['quantity'] ?? 1) as num;
                  final packing = item['packing'] ?? '';
                  final subtotal = (price * qty).toInt();
                  final imageUrl = item['image'] ?? '';

                  return Card(
                    color: Colors.cyan[50],
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child:
                            imageUrl.isNotEmpty
                                ? Image.network(
                                  imageUrl,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stack) => const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.cyan,
                                      ),
                                )
                                : const Icon(
                                  Icons.image,
                                  size: 60,
                                  color: Colors.cyan,
                                ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(
                          color: Colors.cyan,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '₹${price.toInt()} × ${qty.toInt()} • $packing',
                        style: const TextStyle(color: Colors.cyan),
                      ),
                      trailing: Text(
                        '₹$subtotal',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(),
            Text(
              'Total: ₹$totalPrice',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.cyan,
              ),
            ),
            const Divider(),
            const SizedBox(height: 10),
            const Text(
              'Select Payment Method:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ListTile(
              title: const Text('Cash On Delivery'),
              leading: Radio<String>(
                value: 'Cash On Delivery',
                groupValue: paymentMethod,
                onChanged: (value) => setState(() => paymentMethod = value),
              ),
            ),
            ListTile(
              title: const Text('Card Payment'),
              leading: Radio<String>(
                value: 'Card Payment',
                groupValue: paymentMethod,
                onChanged: (value) => setState(() => paymentMethod = value),
              ),
            ),
            ListTile(
              title: const Text('UPI Payment'),
              leading: Radio<String>(
                value: 'UPI Payment',
                groupValue: paymentMethod,
                onChanged: (value) => setState(() => paymentMethod = value),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: totalPrice > 0 ? _proceedPayment : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Proceed to Pay',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
