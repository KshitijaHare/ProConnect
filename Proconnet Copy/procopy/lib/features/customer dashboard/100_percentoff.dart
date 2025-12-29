import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/cart_page.dart';
import 'package:procopy/features/customer%20dashboard/spin_page.dart'; // ✅ Import your Spin Page

class HundredOffPage extends StatelessWidget {
  const HundredOffPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          '₹100 OFF 🎉',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF00838F),
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // ✅ Navigate to Spin Page instead of pop
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SpinWinApp()),
            );
          },
        ),
        actions: [
          // 🛒 Cart Navigation Button
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🔹 Top Banner
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF00838F),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Text(
                    '🎁 Limited Time Offer!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '₹100 OFF',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // 🔹 Example Products
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.75,
                children: const [
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRvo3MaSFYbM-HAXJxRS_cTxVrANCVDZ2o8Vw&s',
                    title: 'Aromatic Candle Set',
                    oldPrice: '₹499',
                    newPrice: '₹299 ',
                    priceValue: 299,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQEy6eKAoGWz5444I9aq7ppZ0q4xXhkdDmCgQ&s',
                    title: 'soap',
                    oldPrice: '₹299',
                    newPrice: '₹299 (2 for 1)',
                    priceValue: 599,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRvo3MaSFYbM-HAXJxRS_cTxVrANCVDZ2o8Vw&s',
                    title: 'Aromatic Candle Set',
                    oldPrice: '₹499',
                    newPrice: '₹499 (Buy 1 Get 1)',
                    priceValue: 499,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTZfoknyr3RJXlGE6mWxFSb3b0_z6FR1liKxg&s',
                    title: 'Perfume Mist',
                    oldPrice: '₹699',
                    newPrice: '₹299',
                    priceValue: 299,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSB6vhGMnHgrrJNXjhH1_qktbbLop0JEGUtUg&s',
                    title: 'earbuds',
                    oldPrice: '₹2000',
                    newPrice: '₹599 (',
                    priceValue: 599,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTvJJ26cPD6K89H5saRm0dpPtywZRvhC7gsmg&s',
                    title: 'Watch',
                    oldPrice: '₹5000',
                    newPrice: '₹2999',
                    priceValue: 2999,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTUVszzVgoVCnOpDOyA9NiHQRnnm8uBA7ZVMg&s',
                    title: 'incense sticks',
                    oldPrice: '₹199',
                    newPrice: '₹90 ',
                    priceValue: 90,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// 🔹 Product Card with Add-to-Cart Navigation
class _OfferCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String oldPrice;
  final String newPrice;
  final int priceValue;

  const _OfferCard({
    required this.imageUrl,
    required this.title,
    required this.oldPrice,
    required this.newPrice,
    required this.priceValue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.cyan.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              imageUrl,
              height: 130,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            oldPrice,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            newPrice,
            style: const TextStyle(
              color: const Color(0xFF00838F),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00838F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                // 🛒 Navigate to Cart Page with Product Data
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => CartPage(
                          productName: title,
                          productImage: imageUrl,
                          productPrice: priceValue,
                        ),
                  ),
                );
              },
              child: const Text(
                'Shop Now',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
