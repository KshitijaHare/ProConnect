import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/seeds_detals.dart';
//import 'package:procopy/incenseSticks_details.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';

class SeedsDetails extends StatelessWidget {
  final String categoryName;

  const SeedsDetails({super.key, required this.categoryName});

  // Dummy product list for demo (replace with your Firestore data later)
  final List<Map<String, dynamic>> products = const [
    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ9_H139mUWM_1egyGTEGm_yNxELdPDhsBdng&s',
      'price': 100,
    },

    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTulyagbZlhDp5kbXKzcGo09EIR2dorFSb3AQ&s',
      'price': 250,
    },
    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRyPZrfMQ9r6jJM0NZeRvQ8kua-kr2t4jY3sw&s',
      'price': 150,
    },

    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_hXaHnj1dkgG1CM5QGXs0TvKBqOo4pUkSgA&s',
      'price': 200,
    },
    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_hXaHnj1dkgG1CM5QGXs0TvKBqOo4pUkSgA&s',
      'price': 300,
    },

    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTOolU4pVxZVWRMuBjYzhQ72B_FkCw_cnL9iw&s',
      'price': 200,
    },
    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTOolU4pVxZVWRMuBjYzhQ72B_FkCw_cnL9iw&s',
      'price': 300,
    },
    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQIsJNIN3I0yf_QwheiLwwAtMavOkdi5XvUIQ&s',
      'price': 200,
    },
    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSiWGGHVMwy88Eb20XWihXVedAjEYwcfJgzYg&s',
      'price': 200,
    },
    {
      'name': 'Seeds',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQWlAOshH8Wsbjr2goBBy8xL6VCil9uo-bxtw&s',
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
                        (context) => SeedsCustmDetailpage(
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
