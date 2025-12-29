import 'package:flutter/material.dart';
import 'package:procopy/orderTracking_page.dart';
import 'package:qr_flutter/qr_flutter.dart';

class DynamicQRPage extends StatefulWidget {
  const DynamicQRPage({
    super.key,
    required List<Map<String, dynamic>> cartItems,
    required int totalAmount,
  });

  @override
  State<DynamicQRPage> createState() => _DynamicQRPageState();
}

class _DynamicQRPageState extends State<DynamicQRPage> {
  final TextEditingController _upiController = TextEditingController(
    text: "vaibhavi@oksbi",
  );
  final TextEditingController _nameController = TextEditingController(
    text: "Vaibhavi Shop",
  );
  final TextEditingController _amountController = TextEditingController(
    text: "100",
  );

  String? _generatedQRData;

  void _generateQR() {
    final upiId = _upiController.text.trim();
    final name = Uri.encodeComponent(_nameController.text.trim());
    final amount = _amountController.text.trim();

    if (upiId.isEmpty || name.isEmpty || amount.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("⚠ Please fill all fields")));
      return;
    }

    // ✅ Create UPI Payment URI
    final qrData =
        "upi://pay?pa=$upiId&pn=$name&am=$amount&cu=INR&tn=E-commerce%20Payment";

    setState(() {
      _generatedQRData = qrData;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate UPI Payment QR'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextField(
              controller: _upiController,
              decoration: const InputDecoration(
                labelText: "UPI ID",
                hintText: "example@oksbi",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Account Holder Name",
                hintText: "Enter name to show in payment",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Amount (₹)",
                hintText: "Enter amount",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),

            // 🔘 Generate Button
            ElevatedButton.icon(
              onPressed: _generateQR,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 30,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.qr_code),
              label: const Text(
                "Generate QR Code",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),

            const SizedBox(height: 30),

            // 🧾 Show QR when generated
            if (_generatedQRData != null) ...[
              const Text(
                "Scan this QR with any UPI app",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              QrImageView(
                data: _generatedQRData!,
                version: QrVersions.auto,
                size: 250.0,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  // After payment, go to order tracking
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => OrderTrackingPage(
                            totalAmount:
                                int.tryParse(_amountController.text) ?? 0,
                            orderedItems: const [],
                            currentStep: 0,
                            orderId: '',
                          ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 40,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Proceed to Track Order",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
