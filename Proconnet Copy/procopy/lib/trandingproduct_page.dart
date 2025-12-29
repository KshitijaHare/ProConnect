import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/cart_page.dart';

class TrendingProductsPage extends StatelessWidget {
  const TrendingProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> trendingProducts = [
      {
        'name': 'Lavender Incense Sticks',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBpjfmoFUkZBvPgoMpWmhF4r_5EMLjdjxKkA&s',
        'price': 300,
        'rating': 4.7,
      },
      {
        'name': 'iPhone17',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNm1B1rtXStS6URGnKHFucR7E3sKQDqt0SqQ&s',
        'price': 70000,
        'rating': 4.5,
      },
      {
        'name': 'Scented Candles Set',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRvo3MaSFYbM-HAXJxRS_cTxVrANCVDZ2o8Vw&s',
        'price': 150,
        'rating': 4.9,
      },
      {
        'name': 'Bamboo Plant Pot',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSaNC5QSQQy6H6SSuII8OYFOU5uHvW8ShrWAw&s',
        'price': 549,
        'rating': 4.4,
      },
      {
        'name': 'Lavender Incense Sticks',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBpjfmoFUkZBvPgoMpWmhF4r_5EMLjdjxKkA&s',
        'price': 300,
        'rating': 4.7,
      },
      {
        'name': 'Galaxy Z Fold4',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTTRuD-l8cJo-okW1EKscFqQPp25KgsA-3hxQ&s',
        'price': 40000,
        'rating': 4.7,
      },
      {
        'name': 'watch',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRrFsBlZSYstB-5KOcKaFesl9ob5Z7PKbzFCg&s',
        'price': 1500,
        'rating': 4.7,
      },
      {
        'name': 'Watch',
        'image':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZa4EIgysmT7FHM4YbnXor58XhhDn9HsAHDw&s',
        'price': 2000,
        'rating': 4.7,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('🔥 Trending Products'),
        backgroundColor: const Color(0xFF00838F),
        centerTitle: true,
      ),
      backgroundColor: Colors.grey[100],
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: trendingProducts.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.7,
        ),
        itemBuilder: (context, index) {
          final product = trendingProducts[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: Image.network(
                    product['image'],
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '₹${product['price']}',
                        style: const TextStyle(
                          color: const Color(0xFF00838F),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text('${product['rating']}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00838F),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => CartPage(
                                      productName: product['name'],
                                      productImage: product['image'],
                                      productPrice: product['price'],
                                    ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          label: const Text('Add to Cart'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
