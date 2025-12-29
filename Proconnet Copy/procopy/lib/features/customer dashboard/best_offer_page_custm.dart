import 'package:flutter/material.dart';

class BestOffersPage extends StatelessWidget {
  const BestOffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('💰 Best Offers'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.local_offer, color: Colors.orange),
              title: Text('50% off Electronics'),
              subtitle: Text('From ₹999 – grab it now!'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.local_offer, color: Colors.orange),
              title: Text('Buy 1 Get 1 Free'),
              subtitle: Text('On select festive items'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.local_offer, color: Colors.orange),
              title: Text('Mega Sale on Gadgets'),
              subtitle: Text('Up to 70% off!'),
            ),
          ),
        ],
      ),
    );
  }
}
