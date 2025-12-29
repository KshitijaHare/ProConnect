import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/incenseSticks_details.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';

class Agricluture extends StatelessWidget {
  final String categoryName;

  const Agricluture({
    super.key,
    required this.categoryName,
    required productName,
    required productImage,
    required productPrice,
  });

  // Dummy product list for demo (replace with your Firestore data later)
  final List<Map<String, dynamic>> products = const [
    {
      'name': 'Agricluture products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRjQj8jHebIH9rYvdjfJH-ygtgvI7I6rAsFgw&s',
      'price': 100,
    },

    {
      'name': 'Agricluture products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSckZ8gTPMOODtT7qbqmRcWVwchMEbvuwTzeg&s',
      'price': 250,
    },
    {
      'name': 'Agricluture products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQYJrmsw5_7iOKbWDMB3_eCafDI_FjzehY9Kg&s',
      'price': 150,
    },

    {
      'name': 'Agricluture products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQMrWZgpndABgJ7pl-9S3zal07fkuGHe2_a8A&s',
      'price': 200,
    },
    {
      'name': 'Agricluture products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSrjw0mZDfaC9VrirGyhl0i-PN5QG8eswIOHQ&s',
      'price': 300,
    },

    {
      'name': 'Incense Sticks',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQGIQnLPTePlBJYKH3cBpHV7wz4U8v4YyyV7w&s',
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
                        (context) => Agricluture(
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
