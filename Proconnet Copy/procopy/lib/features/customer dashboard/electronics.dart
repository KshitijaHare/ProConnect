import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/electronics_detail.dart';
//import 'package:procopy/electronics_detail.dart';

class ElectronicsPage extends StatelessWidget {
  final String categoryName;

  const ElectronicsPage({super.key, required this.categoryName});

  // Dummy product list for demo (replace with your Firestore data later)
  final List<Map<String, dynamic>> products = const [
    {
      'name': 'Product 1',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRVuPoZc8VOpCNmp-5NLln2sXTwZMvweERD7w&s',
      'price': 100000,
    },
    {
      'name': 'Product 2',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQP2hn7som2LkRdkolvVcxaUH78WRRA6pNpoA&s',
      'price': 70000,
    },
    {
      'name': 'Product 3',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTvJJ26cPD6K89H5saRm0dpPtywZRvhC7gsmg&s',
      'price': 1150,
    },
    {
      'name': 'Product 4',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQBXbz644QA2ZAD2nNyO9cgTwT6q_sXcVuZyw&s',
      'price': 2000,
    },
    {
      'name': 'Product 5',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT_dQvcd7e9mf18u26YXjGVnURTQt5vyeqIOw&s',
      'price': 150000,
    },
    {
      'name': 'Product 6',
      'image':
          'https://www.shutterstock.com/image-vector/3d-wireless-headphones-mockup-set-260nw-2130630635.jpg',
      'price': 2500,
    },
    {
      'name': 'Product 7',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTJED6TNNY6B0yZc1l3e56YYSyuBMhKsEO-qA&s',
      'price': 89999,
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
                        (context) => ElectronicCustmDetailpage(
                          productName: product['name'],
                          productImage: product['image'],
                          productPrice: product['price'],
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
