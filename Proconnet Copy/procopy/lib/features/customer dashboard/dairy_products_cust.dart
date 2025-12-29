import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/incenseSticks_details.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';
//import 'package:flutter_projectproconnect/incense_detailpage.dart';

class DairyCustmproduct extends StatelessWidget {
  final String categoryName;

  const DairyCustmproduct({
    super.key,
    required this.categoryName,
    required productName,
    required productImage,
    required productPrice,
  });

  // Dummy product list for demo (replace with your Firestore data later)
  final List<Map<String, dynamic>> products = const [
    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTx9KjvpcVgdGSCKVF7ucoDr2kdcFRtarngoA&s',
      'price': 100,
    },

    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRWui6Kq_VojBntp_bpzZJln5Mee65Rj-hB6w&s',
      'price': 250,
    },
    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTyMd_6v9C9nl_sa4p71VBF3zCqUrSqRNezDw&s',
      'price': 150,
    },

    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQJgyFp_EhUcPxC6jRnND9EuDrW5UtIc6IxAQ&s',
      'price': 200,
    },
    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRDGB1J5XOprzyfbME38ssEgHU-IGAOcQr4gQ&s',
      'price': 300,
    },

    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTjSKjyMqyne2avYcN0W5_5FtMx7BIrtHRVqw&s',
      'price': 200,
    },
    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGk1mwssp6LKFOoNCI5hHAatqH8U2k0sCiFQ&s',
      'price': 300,
    },
    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT-nnN7UoEhdxmNLe9pGAGG2Ov7YZbGggSOuA&s',
      'price': 200,
    },
    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSMz0v8cHXn_gCWiIBAHYP0SZNGCmjl8Mvm-Q&s',
      'price': 20,
    },
    {
      'name': 'Dairy products',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRY4yeoqxt--M47eisRsXiF7LMuEU92K4wUvg&s',
      'price': 59,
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
                        (context) => DairyCustmproduct(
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
