import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/cart_page.dart';
import 'package:procopy/features/customer%20dashboard/spin_page.dart'; // ✅ Import your Spin Page

class BuyOneGetOnePage extends StatelessWidget {
  const BuyOneGetOnePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Buy 1 Get 1 Offer 🎉',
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
                    'Buy 1 Get 1 Free on Selected Items!',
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
                    newPrice: '₹499 (Buy 1 Get 1)',
                    priceValue: 499,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQEy6eKAoGWz5444I9aq7ppZ0q4xXhkdDmCgQ&s',
                    title: 'Luxury Soap Pack',
                    oldPrice: '₹299',
                    newPrice: '₹299 (2 for 1)',
                    priceValue: 299,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRjaPH_VG3TfB3uVEc8keksODw3iCWYyeYoZw&s',
                    title: 'Perfume Mist',
                    oldPrice: '₹699',
                    newPrice: '₹699 (BOGO)',
                    priceValue: 699,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRVuPoZc8VOpCNmp-5NLln2sXTwZMvweERD7w&s',
                    title: 'Laptop',
                    oldPrice: '₹7000000',
                    newPrice: '₹4399 (2 for 1)',
                    priceValue: 4399,
                  ),
                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTsOGZPpbl5v66BFZdAzDjcno1IvpvAz-kypQ&s',
                    title: 'Scented Candle Jar',
                    oldPrice: '₹599',
                    newPrice: '₹599 (Buy 1 Get 1)',
                    priceValue: 599,
                  ),

                  _OfferCard(
                    imageUrl:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRislCU245RCC0vP-LiXLxuMKeQd2JqEvslbQ&s',
                    title: 'ice-cream',
                    oldPrice: '₹100',
                    newPrice: '₹100',
                    priceValue: 100,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 5),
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
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 25,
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
