import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WPaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const WPaymentPage({Key? key, required this.cartItems}) : super(key: key);

  @override
  State<WPaymentPage> createState() => _WPaymentPageState();
}

class _WPaymentPageState extends State<WPaymentPage> {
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

  /// ✅ Calculate total price safely
  void _calculateTotal() {
    totalPrice = widget.cartItems.fold(0, (sum, item) {
      final price = item['price'];
      final qty = item['qty'] ?? item['quantity'] ?? 1;

      final priceNum = (price is num) ? price : 0;
      final qtyNum = (qty is num) ? qty : 1;

      return sum + (priceNum * qtyNum).toInt();
    });
  }

  /// ✅ Save order to Firestore and show added data
  Future<void> _saveOrder(String paymentStatus) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final newOrder = {
      'items': widget.cartItems,
      'totalPrice': totalPrice,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'timestamp': FieldValue.serverTimestamp(),
    };

    final docRef = await firestore.collection('orders').add(newOrder);
    await prefs.remove('cartItems');

    // Fetch back the added order
    final addedOrder = await docRef.get();

    if (context.mounted) {
      final data = addedOrder.data()!;
      showDialog(
        context: context,
        builder:
            (_) => AlertDialog(
              title: const Text('Order Added Successfully ✅'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Order ID: ${docRef.id}"),
                    const SizedBox(height: 6),
                    Text("Payment Status: ${data['paymentStatus']}"),
                    Text("Payment Method: ${data['paymentMethod']}"),
                    Text("Total Amount: ₹${data['totalPrice']}"),
                    const Divider(),
                    const Text(
                      "Ordered Items:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    for (var item in (data['items'] as List))
                      Text("- ${item['title']} × ${item['qty'] ?? 1}"),
                  ],
                ),
              ),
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
    }
  }

  /// ✅ Razorpay Handlers
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await _saveOrder("Success");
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
                onPressed: () {
                  Navigator.pop(context);
                },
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

  /// ✅ Open Razorpay Checkout
  void _openRazorpayCheckout() {
    var options = {
      'key': 'rzp_test_RaRMKFeEHVTd89', // replace with your key
      'amount': totalPrice * 100, // in paise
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

  /// ✅ Launch PhonePe / UPI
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

  /// ✅ Handle payment button tap
  void _proceedPayment() {
    if (paymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    switch (paymentMethod) {
      case 'Cash On Delivery':
        _saveOrder("Pending");
        break;

      case 'Card Payment':
        _openRazorpayCheckout();
        break;

      case 'UPI Payment':
        _launchPhonePeUPI();
        break;
    }
  }

  /// ✅ UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review & Pay'),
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
                                color: const Color(0xFF00838F),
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
                        '₹${price.toInt()} × ${qty.toInt()}  •  ${item['packing'] ?? ''}',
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
            Text(
              'Total: ₹$totalPrice',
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
              onPressed: totalPrice > 0 ? _proceedPayment : null,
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
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
