import 'package:flutter/material.dart';
//import 'package:procopy/orderTracking_page.dart';
//import 'package:procopy/qr.dart';
import 'package:procopy/qr.dart';
//import 'package:procopy/qr_scanner_page.dart';

class CheckoutCustmPaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  const CheckoutCustmPaymentPage({super.key, required this.cartItems});

  @override
  State<CheckoutCustmPaymentPage> createState() => _CheckoutCustmPaymentPageState();
}

class _CheckoutCustmPaymentPageState extends State<CheckoutCustmPaymentPage> {
  String _selectedPayment = 'card';
  bool _saveCard = false;

  @override
  Widget build(BuildContext context) {
    double totalAmount = _calculateTotalAmount();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Order Summary
            Text(
              'Order Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (var item in widget.cartItems) ...[
                      _orderItemRow(
                        item['name'],
                        item['quantity'],
                        item['price'].toDouble(),
                      ),
                      if (widget.cartItems.indexOf(item) !=
                          widget.cartItems.length - 1)
                        const Divider(),
                    ],
                    const Divider(),
                    _priceRow('Subtotal', totalAmount - 50),
                    const SizedBox(height: 8),
                    _priceRow('Shipping', 50),
                    const SizedBox(height: 8),
                    _priceRow('Total', totalAmount, isBold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. Payment Method
            Text(
              'Choose payment method',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _paymentOptionTile(
              context,
              id: 'card',
              title: 'Credit / Debit Card',
              icon: Icons.credit_card,
            ),
            _paymentOptionTile(
              context,
              id: 'upi',
              title: 'UPI / Wallet',
              icon: Icons.account_balance_wallet,
            ),

            const SizedBox(height: 24),

            // 3. Card Fields
            if (_selectedPayment == 'card') _cardInputSection(),

            const SizedBox(height: 32),

            // 4. Pay Now Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Navigate to QRScannerPage
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>DynamicQRPage(
                        cartItems: widget.cartItems,
                        totalAmount: totalAmount.toInt(),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Pay Now',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateTotalAmount() {
    double subtotal = 0;
    for (var item in widget.cartItems) {
      subtotal += item['price'] * item['quantity'];
    }
    return subtotal + 50; // shipping
  }

  Widget _orderItemRow(String name, int qty, double price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('$name × $qty'),
        Text('₹${(price * qty).toStringAsFixed(0)}'),
      ],
    );
  }

  Widget _priceRow(String label, double price, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null),
        Text(
          '₹${price.toStringAsFixed(0)}',
          style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null,
        ),
      ],
    );
  }

  Widget _paymentOptionTile(BuildContext context,
      {required String id, required String title, required IconData icon}) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPayment = id;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedPayment == id
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
            width: _selectedPayment == id ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
            if (_selectedPayment == id)
              Icon(Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary),
          ],
        ),
      ),
    );
  }

  Widget _cardInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Card Number',
            hintText: '1234 5678 9012 3456',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Expiry',
                  hintText: 'MM/YY',
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: TextFormField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'CVV',
                  hintText: '123',
                ),
                obscureText: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          value: _saveCard,
          onChanged: (v) {
            setState(() {
              _saveCard = v ?? false;
            });
          },
          title: const Text('Save this card for next time'),
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ],
    );
  }
}
