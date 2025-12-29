import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/incenseSticks_details.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';

class DiwaliDetailCutmpage extends StatelessWidget {
  final String categoryName;

  const DiwaliDetailCutmpage({
    super.key,
    required this.categoryName,
    required productImage,
    required productName,
    required productPrice,
  });

  // Dummy product list for demo (replace with your Firestore data later)
  final List<Map<String, dynamic>> products = const [
    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSL7_VcHUy5zzheb_TBvdYjjo9Z3t_NRkPvzw&s',
      'price': 100,
    },

    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSKgaqS4bTWN0lj07kzJAJhcawUohaDRNxxug&s',
      'price': 250,
    },
    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRwp2sgr8FDU3rS36JuUOJbeqCx0K1gUgJhkQ&s',
      'price': 150,
    },

    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSbiO9Gx2FUVTQnXPlH1DIUEpmu6rz95340JQ&s',
      'price': 200,
    },
    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQEllXS-fHL_5KJ5jGQAQ8MiOISnhjbubaftw&s',
      'price': 300,
    },

    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRwp2sgr8FDU3rS36JuUOJbeqCx0K1gUgJhkQ&s',
      'price': 200,
    },
    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS1AmlHvbBq3qrwouj5umbcaDOqYlCseS9VOg&s',
      'price': 300,
    },
    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSMQ2OmBxikG-LbkX-7wBA1yM20TDNSWpdW1Q&s',
      'price': 200,
    },
    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQnfxPZ1WGj0I-8bR2NXS8rHclnK85iZ5lbLw&s',
      'price': 200,
    },
    {
      'name': 'Diwali products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSSiVVI6aX7574JA9RbYQhKKLV5o2fUp1LrCg&s',
      'price': 200,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: GridView.builder(
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 products per row
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.7,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return InkWell(
              onTap: () {
                // Navigate to product detail page
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (context) => DiwaliDetailCutmpage(
                          productName: product['name'],
                          productImage: product['image'],
                          productPrice: product['price'],
                          categoryName: '',
                        ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 3,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        child: Image.network(
                          product['image'],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '₹${product['price']}',
                            style: const TextStyle(color: Colors.cyan),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
