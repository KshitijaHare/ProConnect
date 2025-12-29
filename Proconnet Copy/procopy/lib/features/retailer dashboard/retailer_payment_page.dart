import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RetailerPaymentPage extends StatefulWidget {
  final String orderId;
  final double total;
  final List<Map<String, dynamic>> cartItems; // ✅ added cartItems

  const RetailerPaymentPage({
    Key? key,
    required this.orderId,
    required this.total,
    required this.cartItems,
    required Map<String, dynamic> product,
  }) : super(key: key);

  @override
  State<RetailerPaymentPage> createState() => _RetailerPaymentPageState();
}

class _RetailerPaymentPageState extends State<RetailerPaymentPage> {
  Razorpay? _razorpay;
  String? paymentMethod;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  Future<void> _updateOrder(String paymentStatus) async {
    final firestore = FirebaseFirestore.instance;
    try {
      await firestore.collection('retailer_orders').doc(widget.orderId).update({
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'paymentTimestamp': FieldValue.serverTimestamp(),
      });
      log("✅ Order updated: $paymentStatus");
    } catch (e) {
      log("❌ Error updating order: $e");
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await _updateOrder("Success");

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
    await _updateOrder("Failed");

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
      'key': 'rzp_test_RaRMKFeEHVTd89',
      'amount': widget.total * 100,
      'name': 'Retailer Store',
      'description': 'Retailer Order Payment',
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
        'upi://pay?pa=your-vpa@okaxis&pn=Retailer%20Store&am=${widget.total}&cu=INR&tn=Retailer%20Payment';
    final phonePeIntent =
        'intent://pay?pa=your-vpa@okaxis&pn=Retailer%20Store&am=${widget.total}&cu=INR&tn=Retailer%20Payment#Intent;package=com.phonepe.app;scheme=upi;end';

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

  void _proceedPayment() async {
    if (paymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select payment method')),
      );
      return;
    }

    switch (paymentMethod) {
      case 'Cash On Delivery':
        await _updateOrder("Pending");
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Retailer Payment'),
        backgroundColor: const Color(0xFF00838F),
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

            // ✅ List of Added Products
            Expanded(
              child: ListView.builder(
                itemCount: widget.cartItems.length,
                itemBuilder: (context, index) {
                  final item = widget.cartItems[index];
                  final price = (item['price'] ?? 0) as num;
                  final qty = (item['qty'] ?? 1) as num;
                  final subtotal = (price * qty).toInt();

                  return Card(
                    color: Colors.cyan[50],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item['image'] ?? '',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stack) => const Icon(
                                Icons.image_not_supported,
                                color: Colors.cyan,
                              ),
                        ),
                      ),
                      title: Text(
                        item['title'] ?? 'Unnamed Product',
                        style: const TextStyle(
                          color: const Color(0xFF00838F),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '₹${price.toInt()} × ${qty.toInt()}  •  ${item['category'] ?? ''}',
                        style: const TextStyle(color: Colors.cyan),
                      ),
                      trailing: Text(
                        '₹$subtotal',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF00838F),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(),

            // ✅ Total Price
            Text(
              'Total: ₹${widget.total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF00838F),
              ),
            ),
            const Divider(),
            const SizedBox(height: 10),

            const Text(
              'Select Payment Method:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            // ✅ Payment Method Options
            ListTile(
              title: const Text('Cash On Delivery'),
              leading: Radio<String>(
                value: 'Cash On Delivery',
                groupValue: paymentMethod,
                onChanged: (value) {
                  setState(() => paymentMethod = value);
                },
              ),
            ),
            ListTile(
              title: const Text('Card Payment (Razorpay)'),
              leading: Radio<String>(
                value: 'Card Payment',
                groupValue: paymentMethod,
                onChanged: (value) {
                  setState(() => paymentMethod = value);
                },
              ),
            ),
            ListTile(
              title: const Text('UPI Payment (PhonePe)'),
              leading: Radio<String>(
                value: 'UPI Payment',
                groupValue: paymentMethod,
                onChanged: (value) {
                  setState(() => paymentMethod = value);
                },
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _proceedPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00838F),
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
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
