// import 'package:flutter/material.dart';
// import 'package:procopy/model/wholesalerhomepage_model.dart';
// import 'package:procopy/view/wishlist_screen.dart';
// import 'cart_screen.dart';
// import 'customer_view_model.dart';

// class CustomerHomePage extends StatefulWidget {
//   const CustomerHomePage({super.key});

//   @override
//   State<CustomerHomePage> createState() => _CustomerHomePageState();
// }

// class _CustomerHomePageState extends State<CustomerHomePage> {
//   final CustomerViewModel viewModel = CustomerViewModel();
//   final List<ProductModel> cartItems = [];
//   final List<ProductModel> wishlistItems = [];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           "ProConnect",
//           style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
//         ),
//         backgroundColor: const Color(0xFF00838F),
//         elevation: 2,
//         actions: [
//           // Wishlist Button
//           IconButton(
//             icon: const Icon(Icons.favorite, color: Colors.redAccent),
//             tooltip: "Wishlist",
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder:
//                       (_) => WishlistScreen(
//                         wishlistItems: List.from(wishlistItems),
//                       ),
//                 ),
//               );
//             },
//           ),

//           // Cart Button
//           IconButton(
//             icon: const Icon(Icons.shopping_cart),
//             tooltip: "Cart",
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => CartPage(cartItems: List.from(cartItems)),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),

//       // Body
//       body: ListView(
//         physics: const BouncingScrollPhysics(),
//         children: [
//           // 🔹 Banner Section
//           SizedBox(
//             height: 180,
//             child: PageView.builder(
//               controller: PageController(viewportFraction: 0.9),
//               itemCount: viewModel.bannerImages.length,
//               itemBuilder: (context, index) {
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 5),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(15),
//                     child: Image.network(
//                       viewModel.bannerImages[index],
//                       fit: BoxFit.cover,
//                       loadingBuilder: (context, child, progress) {
//                         if (progress == null) return child;
//                         return const Center(
//                           child: CircularProgressIndicator(color: Colors.cyan),
//                         );
//                       },
//                       errorBuilder:
//                           (context, error, stackTrace) => const Center(
//                             child: Icon(
//                               Icons.broken_image,
//                               size: 60,
//                               color: Colors.grey,
//                             ),
//                           ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

//           const SizedBox(height: 12),

//           // 🔹 Categories Section
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10),
//             child: const Text(
//               "Categories",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//           ),

//           const SizedBox(height: 8),

//           SizedBox(
//             height: 100,
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: viewModel.categories.length,
//               itemBuilder: (context, index) {
//                 final category = viewModel.categories[index];
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 10),
//                   child: Column(
//                     children: [
//                       CircleAvatar(
//                         radius: 30,
//                         backgroundColor: Colors.cyan.shade100,
//                         child: ClipOval(
//                           child: Image.network(
//                             category['iconUrl'],
//                             width: 50,
//                             height: 50,
//                             fit: BoxFit.cover,
//                             errorBuilder:
//                                 (context, error, stackTrace) =>
//                                     const Icon(Icons.error),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 5),
//                       Text(
//                         category['name'],
//                         style: const TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           const SizedBox(height: 12),

//           // 🔹 Products Grid
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10),
//             child: GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: viewModel.products.length,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 mainAxisSpacing: 12,
//                 crossAxisSpacing: 12,
//                 childAspectRatio: 0.72,
//               ),
//               itemBuilder: (context, index) {
//                 final product = viewModel.products[index];
//                 final isWishlisted = wishlistItems.contains(product);

//                 return Card(
//                   elevation: 3,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   clipBehavior: Clip.antiAlias,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Stack(
//                         children: [
//                           // Product Image
//                           Image.network(
//                             product.imageUrl,
//                             height: 140,
//                             width: double.infinity,
//                             fit: BoxFit.cover,
//                             errorBuilder:
//                                 (context, error, stackTrace) =>
//                                     const Icon(Icons.broken_image, size: 60),
//                           ),

//                           // Wishlist Icon
//                           Positioned(
//                             right: 8,
//                             top: 8,
//                             child: GestureDetector(
//                               onTap: () {
//                                 setState(() {
//                                   if (isWishlisted) {
//                                     wishlistItems.remove(product);
//                                   } else {
//                                     wishlistItems.add(product as ProductModel);
//                                   }
//                                 });

//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(
//                                     content: Text(
//                                       isWishlisted
//                                           ? '${product.name} removed from wishlist'
//                                           : '${product.name} added to wishlist',
//                                     ),
//                                     duration: const Duration(seconds: 1),
//                                   ),
//                                 );
//                               },
//                               child: CircleAvatar(
//                                 radius: 16,
//                                 backgroundColor: Colors.white,
//                                 child: Icon(
//                                   isWishlisted
//                                       ? Icons.favorite
//                                       : Icons.favorite_border,
//                                   color: Colors.redAccent,
//                                   size: 18,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       // Product Info Section
//                       Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               product.name,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             Text(
//                               "₹${product.price}",
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: const Color(0xFF00838F),
//                               ),
//                             ),
//                             const SizedBox(height: 6),
//                             SizedBox(
//                               width: double.infinity,
//                               child: ElevatedButton(
//                                 onPressed: () {
//                                   setState(() {
//                                     if (!cartItems.contains(product)) {
//                                       cartItems.add(product as ProductModel);
//                                     }
//                                   });

//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     SnackBar(
//                                       content: Text(
//                                         '${product.name} added to cart!',
//                                       ),
//                                       duration: const Duration(seconds: 1),
//                                     ),
//                                   );
//                                 },
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: const Color(0xFF00838F),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                 ),
//                                 child: const Text(
//                                   "Add to Cart",
//                                   style: TextStyle(color: Colors.white),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
