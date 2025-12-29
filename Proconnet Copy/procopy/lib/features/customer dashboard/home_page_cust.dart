// import 'package:flutter/material.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:marquee/marquee.dart';
// import 'package:procopy/features/customer%20dashboard/Agriclurute_page.dart';
// import 'package:procopy/features/customer%20dashboard/Incense_sticks.dart';
// import 'package:procopy/features/customer%20dashboard/best_offer_page_custm.dart';
// import 'package:procopy/features/customer%20dashboard/cart_page.dart';
// import 'package:procopy/features/customer%20dashboard/dairy_products_cust.dart';
// import 'package:procopy/features/customer%20dashboard/diwali_detail_page.dart';
// import 'package:procopy/features/customer%20dashboard/electronics.dart';
// import 'package:procopy/features/customer%20dashboard/order_page_c.dart';
// import 'package:procopy/features/customer%20dashboard/profile_cust.dart';
// import 'package:procopy/features/customer%20dashboard/seeds_page.dart';
// import 'package:procopy/features/customer%20dashboard/spin_page.dart';
// import 'package:procopy/features/customer%20dashboard/wishlist.dart';
// import 'package:procopy/features/splash/supplay_chain.dart';
// import 'package:procopy/trandingproduct_page.dart';
// import 'package:speech_to_text/speech_to_text.dart' as stt;

// // 🛒 Import project pages
// //import 'package:flutter_finalproject/agricluture_product.dart';
// //import 'package:flutter_finalproject/best_offer_page.dart';

// void main() {
//   runApp(const Homepage1());
// }

// // ------------------ MAIN APP ------------------
// class Homepage1 extends StatelessWidget {
//   const Homepage1({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'ProConnect',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(primarySwatch: Colors.cyan),
//       home: const CustomerMainPage(),
//     );
//   }
// }

// // ------------------ CUSTOMER MAIN PAGE ------------------
// class CustomerMainPage extends StatefulWidget {
//   const CustomerMainPage({super.key});

//   @override
//   State<CustomerMainPage> createState() => _CustomerMainPageState();
// }

// class _CustomerMainPageState extends State<CustomerMainPage> {
//   int _selectedIndex = 0;

//   final List<Widget> _screens = const [
//     HomeScreen(),
//     SizedBox(),
//     SizedBox(),
//     OrdersCustPage(),
//     SizedBox(),
//   ];

//   void _onItemTapped(int index) {
//     if (index == 1) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (_) => const WishlistCustmPage()),
//       );
//       return;
//     } else if (index == 2) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (_) => const CartPage()),
//       );
//       return;
//     } else if (index == 4) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => const ProfileCustmPage(userEmail: 'vb@gmail.com'),
//         ),
//       );
//       return;
//     }
//     setState(() {
//       _selectedIndex = index;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _screens[_selectedIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _selectedIndex,
//         selectedItemColor: const Color(0xFF00838F),
//         unselectedItemColor: Colors.grey,
//         type: BottomNavigationBarType.fixed,
//         onTap: _onItemTapped,
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.favorite),
//             label: "Wishlist",
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.shopping_cart),
//             label: "Cart",
//           ),
//           BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Orders"),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
//         ],
//       ),
//     );
//   }
// }

// // ------------------ HOME SCREEN ------------------
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _currentSlideIndex = 0;
//   late stt.SpeechToText _speech;
//   bool _isListening = false;
//   String _searchText = "";

//   final List<String> sliderImages = [
//     'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRvo3MaSFYbM-HAXJxRS_cTxVrANCVDZ2o8Vw&s',
//     'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBpjfmoFUkZBvPgoMpWmhF4r_5EMLjdjxKkA&s',
//     'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQxc1Hhc4Tjnx8uY9X420VX5qGXr7Rl1VrKnw&s',
//   ];

//   final List<Map<String, String>> categories = [
//     {
//       'name': 'Diwali Products',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQcEsn2kaQIcxW8ZLLof5ZlfDvuFJWVr3PGJQ&s',
//     },
//     {
//       'name': 'Incense Sticks',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQLlijYUVFI0FuvYMWvS24wKo7_jaCPmFp9jA&s',
//     },
//     {
//       'name': 'Electronics',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQbvTVdMbl_6v_d74q1__PLdh4bkoz0MiT5Tg&s',
//     },
//     {
//       'name': 'Agriculture Products',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQB3Kxp3x78mc8i7cFnkrf_6jL7xqA416m0UA&s',
//     },
//     {
//       'name': 'Dairy Product',
//       'image':
//           'https://i.pinimg.com/1200x/b5/fb/84/b5fb843522cd96f2f4e4b9832abea75f.jpg',
//     },
//     {
//       'name': 'Seeds',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTxHRQqjT4oZDWL5uaKhwo14HHoov9la8FXOg&s',
//     },
//   ];

//   final List<Map<String, String>> trendingProducts = [
//     {
//       'title': 'Smart Watch',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTEP3MfGRODXfwIbGxZWeatpar3v5yAgQHatg&s',
//       'price': '₹1499',
//     },
//     {
//       'title': 'Agarbatti Pack',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBpjfmoFUkZBvPgoMpWmhF4r_5EMLjdjxKkA&s',
//       'price': '₹149',
//     },
//     {
//       'title': 'Scented Candles Set',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSMQ2OmBxikG-LbkX-7wBA1yM20TDNSWpdW1Q&s',
//       'price': '₹249',
//     },
//   ];

//   final List<Map<String, String>> bestOffers = [
//     {
//       'title': '50% off Electronics',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNm1B1rtXStS6URGnKHFucR7E3sKQDqt0SqQ&s',
//       'price': 'From ₹999',
//     },
//     {
//       'title': 'Buy 1 Get 1 Free',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTz4n38BG9ETBFSyWHV14qJu1_32yKajERK2Q&s',
//       'price': 'Special Deal',
//     },
//     {
//       'title': 'Mega Sale on Gadgets',
//       'image':
//           'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRNBMGbR_nYZlG1y3b4EjU1dVkb6W9ZDnlF7g&s',
//       'price': 'Special Deal',
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _speech = stt.SpeechToText();
//   }

//   void _startListening() async {
//     bool available = await _speech.initialize();
//     if (available) {
//       setState(() => _isListening = true);
//       _speech.listen(
//         onResult: (result) {
//           setState(() {
//             _searchText = result.recognizedWords;
//           });
//         },
//       );
//     }
//   }

//   void _stopListening() {
//     setState(() => _isListening = false);
//     _speech.stop();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF00838F),
//         title: const Text(
//           'ProConnect',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//       ),

//       // ------------------ DRAWER ------------------
//       drawer: Drawer(
//         child: ListView(
//           padding: EdgeInsets.zero,
//           children: [
//             const DrawerHeader(
//               decoration: BoxDecoration(color: Colors.cyan),
//               child: Center(
//                 child: Text(
//                   'ProConnect Menu',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//             ListTile(
//               leading: const Icon(Icons.home),
//               title: const Text('Home'),
//               onTap: () => Navigator.pop(context),
//             ),
//             ListTile(
//               leading: const Icon(Icons.person),
//               title: const Text('Profile'),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder:
//                         (_) =>
//                             const ProfileCustmPage(userEmail: 'vb@gmail.com'),
//                   ),
//                 );
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.favorite),
//               title: const Text('Wishlist'),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const WishlistCustmPage()),
//                 );
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.shopping_cart),
//               title: const Text('Cart'),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const CartPage()),
//                 );
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.inventory),
//               title: const Text('My Orders'),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const OrdersCustPage()),
//                 );
//               },
//             ),
//             const Divider(),
//             ListTile(
//               leading: const Icon(Icons.logout, color: Colors.red),
//               title: const Text('Logout', style: TextStyle(color: Colors.red)),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => ProLoginPage()),
//                 );
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("Logged out successfully")),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),

//       // ------------------ BODY ------------------
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             // 🔍 Search Bar
//             Padding(
//               padding: const EdgeInsets.all(10.0),
//               child: TextField(
//                 controller: TextEditingController(text: _searchText),
//                 decoration: InputDecoration(
//                   prefixIcon: const Icon(Icons.search),
//                   suffixIcon: IconButton(
//                     icon: Icon(
//                       _isListening ? Icons.mic : Icons.mic_none,
//                       color: const Color(0xFF00838F),
//                     ),
//                     onPressed: _isListening ? _stopListening : _startListening,
//                   ),
//                   hintText: "Search for products...",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   filled: true,
//                   fillColor: Colors.white,
//                 ),
//               ),
//             ),

//             // 🖼 Slider
//             CarouselSlider(
//               options: CarouselOptions(
//                 height: 180,
//                 autoPlay: true,
//                 enlargeCenterPage: true,
//                 onPageChanged: (index, reason) {
//                   setState(() => _currentSlideIndex = index);
//                 },
//               ),
//               items:
//                   sliderImages.map((imgUrl) {
//                     return ClipRRect(
//                       borderRadius: BorderRadius.circular(15),
//                       child: Image.network(
//                         imgUrl,
//                         fit: BoxFit.cover,
//                         width: double.infinity,
//                       ),
//                     );
//                   }).toList(),
//             ),

//             const SizedBox(height: 15),
//             _buildSectionTitle('Shop by Category'),
//             _buildCategoryGrid(),

//             const SizedBox(height: 15),
//             _buildSectionTitle('🔥 Trending Products'),
//             _buildHorizontalScroll(trendingProducts),

//             const SizedBox(height: 15),
//             _buildSectionTitle('💰 Best Offers'),
//             _buildHorizontalScroll(bestOffers),

//             const SizedBox(height: 25),
//             _buildSpinAndWinWidget(),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   // ------------------ SECTION TITLE ------------------
//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 10),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//           ),
//           if (title == '🔥 Trending Products' || title == '💰 Best Offers')
//             TextButton(
//               onPressed: () {
//                 if (title == '🔥 Trending Products') {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const TrendingProductsPage(),
//                     ),
//                   );
//                 } else if (title == '💰 Best Offers') {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const BestOffersPage(),
//                     ),
//                   );
//                 }
//               },
//               child: const Text(
//                 "View All →",
//                 style: TextStyle(
//                   color: const Color(0xFF00838F),
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // ------------------ CATEGORY GRID ------------------
//   Widget _buildCategoryGrid() {
//     return GridView.builder(
//       padding: const EdgeInsets.symmetric(horizontal: 10),
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: categories.length,
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 3,
//         childAspectRatio: 0.9,
//         crossAxisSpacing: 10,
//         mainAxisSpacing: 10,
//       ),
//       itemBuilder: (context, index) {
//         final category = categories[index];
//         return InkWell(
//           onTap: () {
//             switch (category['name']) {
//               case 'Diwali Products':
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder:
//                         (_) => DiwaliCustmDetailpage(
//                           productName: '',
//                           productImage: '',
//                           productPrice: 1,
//                         ),
//                   ),
//                 );
//                 break;
//               case 'Incense Sticks':
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder:
//                         (_) => IncenseSticks(categoryName: category['name']!),
//                   ),
//                 );
//                 break;
//               case 'Electronics':
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder:
//                         (_) => ElectronicsPage(categoryName: category['name']!),
//                   ),
//                 );
//                 break;
//               case 'Agriculture Products':
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder:
//                         (_) => Agricluture(
//                           categoryName: category['name']!,
//                           productName: null,
//                           productImage: null,
//                           productPrice: null,
//                         ),
//                   ),
//                 );
//                 break;
//               case 'Dairy Product':
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder:
//                         (_) => DairyCustmproduct(
//                           categoryName: category['name']!,
//                           productName: null,
//                           productImage: null,
//                           productPrice: null,
//                         ),
//                   ),
//                 );
//                 break;
//               case 'Seeds':
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder:
//                         (_) => SeedsDetails(categoryName: category['name']!),
//                   ),
//                 );
//                 break;
//             }
//           },
//           child: Column(
//             children: [
//               Expanded(
//                 child: Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: const [
//                       BoxShadow(color: Colors.black12, blurRadius: 3),
//                     ],
//                   ),
//                   child: Image.network(category['image']!),
//                 ),
//               ),
//               const SizedBox(height: 5),
//               Text(
//                 category['name']!,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(fontSize: 13),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // ------------------ PRODUCT SCROLL ------------------
//   Widget _buildHorizontalScroll(List<Map<String, String>> products) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         children:
//             products.map((product) {
//               return _buildProductCard(
//                 imageUrl: product['image']!,
//                 title: product['title']!,
//                 price: product['price']!,
//               );
//             }).toList(),
//       ),
//     );
//   }

//   Widget _buildProductCard({
//     required String imageUrl,
//     required String title,
//     required String price,
//   }) {
//     return Container(
//       width: 140,
//       margin: const EdgeInsets.only(left: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ClipRRect(
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(12),
//               topRight: Radius.circular(12),
//             ),
//             child: Image.network(
//               imageUrl,
//               height: 100,
//               width: double.infinity,
//               fit: BoxFit.cover,
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   price,
//                   style: const TextStyle(
//                     color: Colors.orange,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 ElevatedButton(
//                   onPressed: () {},
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF00838F),
//                     minimumSize: const Size(double.infinity, 30),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   child: const Text('View', style: TextStyle(fontSize: 12)),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ------------------ SPIN & WIN ------------------
//   Widget _buildSpinAndWinWidget() {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => const SpinWinApp()),
//         );
//       },
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 10),
//         padding: const EdgeInsets.all(15),
//         decoration: BoxDecoration(
//           color: Colors.orange.shade100,
//           borderRadius: BorderRadius.circular(15),
//           boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
//         ),
//         child: Row(
//           children: const [
//             Icon(Icons.casino, size: 35, color: Colors.orange),
//             SizedBox(width: 10),
//             Expanded(
//               child: Text(
//                 "🎉 Spin & Win Exciting Offers!\nTap here to try your luck",
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//             Icon(Icons.arrow_forward_ios, color: Colors.orange),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter_finalproject/Agriclurute_page.dart';
// import 'package:flutter_finalproject/Best_offer.dart';
import 'package:marquee/marquee.dart';
import 'package:procopy/features/agency%20dashboard/orderspage.dart';
import 'package:procopy/features/customer%20dashboard/Agriclurute_page.dart';
import 'package:procopy/features/customer%20dashboard/Diwali_page.dart';
import 'package:procopy/features/customer%20dashboard/Incense_sticks.dart';
import 'package:procopy/features/customer%20dashboard/best_offer_page_custm.dart';
import 'package:procopy/features/customer%20dashboard/cart_page.dart';
import 'package:procopy/features/customer%20dashboard/dairy_products_cust.dart';
import 'package:procopy/features/customer%20dashboard/electronics.dart';
import 'package:procopy/features/customer%20dashboard/order_page_c.dart';
import 'package:procopy/features/customer%20dashboard/profile_cust.dart';
import 'package:procopy/features/customer%20dashboard/seeds_page.dart';
import 'package:procopy/features/customer%20dashboard/spin_page.dart';
import 'package:procopy/features/customer%20dashboard/wishlist.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:procopy/trandingproduct_page.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

// // 🛒 Import project pages
// import 'package:flutter_finalproject/cart_page.dart';
// import 'package:flutter_finalproject/order_page.dart';
// import 'package:flutter_finalproject/profile.dart';
// import 'package:flutter_finalproject/wishlist.dart';
// import 'package:flutter_finalproject/Diwali_page.dart';
// import 'package:flutter_finalproject/Incense_sticks.dart';
// import 'package:flutter_finalproject/electronics.dart';
//import 'package:flutter_finalproject/agricluture_product.dart';
// import 'package:flutter_finalproject/Dairyproducts_page.dart';
// import 'package:flutter_finalproject/seeds_page.dart';
// import 'package:flutter_finalproject/trendingproduct_page.dart';
import 'package:translator/translator.dart';

import 'language_controller.dart';
//import 'package:flutter_finalproject/best_offer_page.dart';

void main() {
  runApp(const HomePage1());
}

// ------------------ MAIN APP ------------------
class HomePage1 extends StatelessWidget {
  const HomePage1({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ProConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.cyan),
      home: const CustomerMainPage(),
    );
  }
}

// ------------------ CUSTOMER MAIN PAGE ------------------
class CustomerMainPage extends StatefulWidget {
  const CustomerMainPage({super.key});

  @override
  State<CustomerMainPage> createState() => _CustomerMainPageState();
}

class _CustomerMainPageState extends State<CustomerMainPage> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SizedBox(),
    SizedBox(),
    OrdersCustPage(),
    SizedBox(),
  ];

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const WishlistCustmPage()),
      );
      return;
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CartPage()),
      );
      return;
    } else if (index == 4) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ProfileCustmPage(userEmail: 'vb@gmail.com'),
        ),
      );
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.cyan,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Wishlist",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Cart",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Orders"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

// ------------------ HOME SCREEN ------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentSlideIndex = 0;
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _searchText = "";
  final GoogleTranslator _translator = GoogleTranslator();
  bool _isTranslating = false;
  String _selectedLanguage = 'en';
  // default English; change to 'hi' or 'mr' when user selects
  // 🆕 Added for translation backup
  final Map<String, String> _originalCategoryNames = {};
  final Map<String, String> _originalProductTitles = {};
  final Map<String, String> _originalOfferTitles = {};

  final List<String> sliderImages = [
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRvo3MaSFYbM-HAXJxRS_cTxVrANCVDZ2o8Vw&s',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBpjfmoFUkZBvPgoMpWmhF4r_5EMLjdjxKkA&s',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQxc1Hhc4Tjnx8uY9X420VX5qGXr7Rl1VrKnw&s',
  ];

  final List<Map<String, String>> categories = [
    {
      'key': 'diwali',
      'name': 'Diwali Products',

      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQcEsn2kaQIcxW8ZLLof5ZlfDvuFJWVr3PGJQ&s',
    },
    {
      'key': 'incense',
      'name': 'Incense Sticks',

      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQLlijYUVFI0FuvYMWvS24wKo7_jaCPmFp9jA&s',
    },
    {
      'key': 'electronics',
      'name': 'Electronics',

      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQbvTVdMbl_6v_d74q1__PLdh4bkoz0MiT5Tg&s',
    },
    {
      'key': 'agriculture',
      'name': 'Agriculture Products',

      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQB3Kxp3x78mc8i7cFnkrf_6jL7xqA416m0UA&s',
    },
    {
      'key': 'dairy',
      'name': 'Dairy Product',

      'image':
          'https://i.pinimg.com/1200x/b5/fb/84/b5fb843522cd96f2f4e4b9832abea75f.jpg',
    },
    {
      'key': 'seeds',
      'name': 'Seeds',

      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTxHRQqjT4oZDWL5uaKhwo14HHoov9la8FXOg&s',
    },
  ];

  final List<Map<String, String>> trendingProducts = [
    {
      'key': 'smartwatch',
      'title': 'Smart Watch',

      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTEP3MfGRODXfwIbGxZWeatpar3v5yAgQHatg&s',
      'price': '₹1499',
    },
    {
      'key': 'agarbatti',
      'title': 'Agarbatti Pack',

      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBpjfmoFUkZBvPgoMpWmhF4r_5EMLjdjxKkA&s',
      'price': '₹149',
    },
    {
      'key': 'candles',
      'title': 'Scented Candles Set',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSMQ2OmBxikG-LbkX-7wBA1yM20TDNSWpdW1Q&s',
      'price': '₹249',
    },
  ];

  final List<Map<String, String>> bestOffers = [
    {
      'key': 'electronics_offer',
      'title': '50% off Electronics',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNm1B1rtXStS6URGnKHFucR7E3sKQDqt0SqQ&s',
      'price': 'From ₹999',
    },
    {
      'key': 'bogo_offer',
      'title': 'Buy 1 Get 1 Free',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTz4n38BG9ETBFSyWHV14qJu1_32yKajERK2Q&s',
      'price': 'Special Deal',
    },
    {
      'key': 'mega_sale',
      'title': 'Mega Sale on Gadgets',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRNBMGbR_nYZlG1y3b4EjU1dVkb6W9ZDnlF7g&s',
      'price': 'Special Deal',
    },
  ];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            _searchText = result.recognizedWords;
          });
        },
      );
    }
  }

  void _stopListening() {
    setState(() => _isListening = false);
    _speech.stop();
  }

  String trendingText = "Trending Products";
  String spinText = "🎡 Spin & Win Exciting Offers!";
  String offerText = "💰 Best Offers";
  String shopText = "Shop by Category";

  String spinDescription =
      "🎉 Spin & Win Exciting Offers!\nTap here to try your luck";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: const Text(
          'ProConnect',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (lang) {
              _translatePage(lang); // ✅ Call translator
            },
            itemBuilder:
                (context) => const [
                  PopupMenuItem(value: 'en', child: Text('English')),
                  PopupMenuItem(value: 'hi', child: Text('Hindi')),
                  PopupMenuItem(value: 'mr', child: Text('Marathi')),
                  PopupMenuItem(value: 'sa', child: Text('Sanskrit')),
                ],
            icon: const Icon(Icons.language, color: Colors.white),
          ),
        ],
      ),

      // ------------------ DRAWER ------------------
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.cyan),
              child: Center(
                child: Text(
                  'ProConnect Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileCustmPage(userEmail: ''),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Wishlist'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WishlistCustmPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('Cart'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('My Orders'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrdersCustPage()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProLoginPage()),
                );
              },
            ),
          ],
        ),
      ),

      // ------------------ BODY ------------------
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🔍 Search Bar
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: TextEditingController(text: _searchText),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.cyan,
                    ),
                    onPressed: _isListening ? _stopListening : _startListening,
                  ),
                  hintText: "Search for products...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),

            // 🖼 Slider
            CarouselSlider(
              options: CarouselOptions(
                height: 180,
                autoPlay: true,
                enlargeCenterPage: true,
                onPageChanged: (index, reason) {
                  setState(() => _currentSlideIndex = index);
                },
              ),
              items:
                  sliderImages.map((imgUrl) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        imgUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    );
                  }).toList(),
            ),

            const SizedBox(height: 15),
            _buildSectionTitle(shopText),

            _buildCategoryGrid(),

            const SizedBox(height: 15),
            _buildSectionTitle(trendingText),

            _buildHorizontalScroll(trendingProducts),

            const SizedBox(height: 15),
            _buildSectionTitle(offerText),

            _buildHorizontalScroll(bestOffers),

            const SizedBox(height: 25),
            _buildSpinAndWinWidget(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _translatePage(String targetLang) async {
    if (_isTranslating) return;
    setState(() => _isTranslating = true);

    try {
      // Save original texts on first run
      if (_originalCategoryNames.isEmpty) {
        for (var c in categories) {
          _originalCategoryNames[c['name']!] = c['name']!;
        }
      }
      if (_originalProductTitles.isEmpty) {
        for (var p in trendingProducts) {
          _originalProductTitles[p['title']!] = p['title']!;
        }
      }
      if (_originalOfferTitles.isEmpty) {
        for (var o in bestOffers) {
          _originalOfferTitles[o['title']!] = o['title']!;
        }
      }

      // If user selected English, restore originals
      if (targetLang == 'en') {
        for (var i = 0; i < categories.length; i++) {
          final orig = _originalCategoryNames.values.elementAt(i);
          categories[i]['name'] = orig;
        }
        for (var i = 0; i < trendingProducts.length; i++) {
          trendingProducts[i]['title'] = _originalProductTitles.values
              .elementAt(i);
        }
        for (var i = 0; i < bestOffers.length; i++) {
          bestOffers[i]['title'] = _originalOfferTitles.values.elementAt(i);
        }
        setState(() {
          _selectedLanguage = 'en';
          _isTranslating = false;
        });
        return;
      }

      // Translate categories
      for (var i = 0; i < categories.length; i++) {
        final name = categories[i]['name']!;
        final trans = await _translator.translate(name, to: targetLang);
        categories[i]['name'] = trans.text;
      }

      // Translate trending products (title + price if needed)
      for (var i = 0; i < trendingProducts.length; i++) {
        final title = trendingProducts[i]['title']!;
        final t = await _translator.translate(title, to: targetLang);
        trendingProducts[i]['title'] = t.text;

        // price often numeric + symbol — safe to leave, but if you want translate:
        final price = trendingProducts[i]['price'] ?? '';
        final p = await _translator.translate(price, to: targetLang);
        trendingProducts[i]['price'] = p.text;
      }

      // Translate bestOffers
      for (var i = 0; i < bestOffers.length; i++) {
        final title = bestOffers[i]['title']!;
        final t = await _translator.translate(title, to: targetLang);
        bestOffers[i]['title'] = t.text;

        final price = bestOffers[i]['price'] ?? '';
        final p = await _translator.translate(price, to: targetLang);
        bestOffers[i]['price'] = p.text;
      }
      final trendingTrans = await _translator.translate(
        trendingText,
        to: targetLang,
      );
      final spinTrans = await _translator.translate(spinText, to: targetLang);
      final offerTrans = await _translator.translate(offerText, to: targetLang);
      final shopTrans = await _translator.translate(shopText, to: targetLang);
      final spinDescTrans = await _translator.translate(
        spinDescription,
        to: targetLang,
      );

      setState(() {
        trendingText = trendingTrans.text;
        spinText = spinTrans.text;
        offerText = offerTrans.text;
        shopText = shopTrans.text;
        spinDescription = spinDescTrans.text;

        _selectedLanguage = targetLang;
        _isTranslating = false;
      });
    } catch (e) {
      setState(() => _isTranslating = false);
      // Keep UI unchanged: show a SnackBar to inform user (non-UI altering)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Translation failed: $e')));
    }
  }

  // ------------------ SECTION TITLE ------------------
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          if (title == '🔥 Trending Products' || title == '💰 Best Offers')
            TextButton(
              onPressed: () {
                if (title == '🔥 Trending Products') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TrendingProductsPage(),
                    ),
                  );
                } else if (title == '💰 Best Offers') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BestOffersPage(),
                    ),
                  );
                }
              },
              child: const Text(
                "View All →",
                style: TextStyle(
                  color: Colors.cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------ CATEGORY GRID ------------------
  Widget _buildCategoryGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.9,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return InkWell(
          onTap: () {
            switch (category['key']) {
              case 'diwali':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => DiwaliDetailCutmpage(
                          categoryName: category['name']!,
                          productImage: null,
                          productName: null,
                          productPrice: null,
                        ),
                  ),
                );
                break;

              case 'incense':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => IncenseSticks(categoryName: category['name']!),
                  ),
                );
                break;

              case 'electronics':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => ElectronicsPage(categoryName: category['name']!),
                  ),
                );
                break;

              case 'agriculture':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => Agricluture(
                          categoryName: category['name']!,
                          productName: null,
                          productImage: null,
                          productPrice: null,
                        ),
                  ),
                );
                break;

              case 'dairy':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => DairyCustmproduct(
                          categoryName: category['name']!,
                          productName: null,
                          productImage: null,
                          productPrice: null,
                        ),
                  ),
                );
                break;

              case 'seeds':
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => SeedsDetails(categoryName: category['name']!),
                  ),
                );
                break;
            }
          },
          child: Column(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 3),
                    ],
                  ),
                  child: Image.network(category['image']!),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                category['name']!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        );
      },
    );
  }

  // ------------------ PRODUCT SCROLL ------------------
  Widget _buildHorizontalScroll(List<Map<String, String>> products) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            products.map((product) {
              return _buildProductCard(
                imageUrl: product['image']!,
                title: product['title']!,
                price: product['price']!,
              );
            }).toList(),
      ),
    );
  }

  Widget _buildProductCard({
    required String imageUrl,
    required String title,
    required String price,
  }) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: Image.network(
              imageUrl,
              height: 100,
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
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  price,
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    minimumSize: const Size(double.infinity, 30),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('View', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------ SPIN & WIN ------------------
  Widget _buildSpinAndWinWidget() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SpinAndWinPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          children: [
            const Icon(Icons.casino, size: 35, color: Colors.orange),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                spinDescription, // ✅ now it will translate
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.orange),
          ],
        ),
      ),
    );
  }
}
