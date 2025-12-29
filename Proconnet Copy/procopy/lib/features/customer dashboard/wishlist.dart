import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/cart_page.dart'; // ✅ Import your Cart Page

class WishlistCustmPage extends StatefulWidget {
  const WishlistCustmPage({super.key});

  @override
  State<WishlistCustmPage> createState() => _WishlistCustmPageState();
}

class _WishlistCustmPageState extends State<WishlistCustmPage> {
  List<Map<String, dynamic>> wishlistItems = [
    {
      'name': 'Incense Sticks',
      'price': 120,
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRkIRNlkHoL_qZrUGs4si9VS5rKx1sGgApbcA&s',
    },
    {
      'name': 'Seeds',
      'price': 899,
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ9_H139mUWM_1egyGTEGm_yNxELdPDhsBdng&s',
    },
    {
      'name': 'Laptop',
      'price': 349,
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRVuPoZc8VOpCNmp-5NLln2sXTwZMvweERD7w&s',
    },
    {
      'name': 'Perfume',
      'price': 499,
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ9_H139mUWM_1egyGTEGm_yNxELdPDhsBdng&s',
    },
  ];

  void removeFromWishlist(int index) {
    setState(() {
      wishlistItems.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'My Wishlist 💖',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF00838F),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              // ✅ Navigate to cart page (empty cart for now)
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartPage()),
              );
            },
          ),
        ],
      ),
      body:
          wishlistItems.isEmpty
              ? const Center(
                child: Text(
                  'Your wishlist is empty 😔',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              )
              : GridView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: wishlistItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 290,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final item = wishlistItems[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(15),
                              ),
                              child: Image.network(
                                item['image'],
                                height: 160,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: CircleAvatar(
                                backgroundColor: Colors.white.withOpacity(0.8),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => removeFromWishlist(index),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            item['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            '₹${item['price']}',
                            style: const TextStyle(
                              fontSize: 15,
                              color: const Color(0xFF00838F),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00838F),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            minimumSize: const Size(double.infinity, 36),
                          ),
                          onPressed: () {
                            // ✅ Send product details to CartPage
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => CartPage(
                                      productName: item['name'],
                                      productImage: item['image'],
                                      productPrice: item['price'],
                                    ),
                              ),
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${item['name']} added to cart!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.shopping_cart_outlined,
                            size: 18,
                          ),
                          label: const Text('Add to Cart'),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  );
                },
              ),
    );
  }
}
