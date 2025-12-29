// file: incense_shop_agency.dart
import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/agency%20dashboard/payment_page_agency.dart';
// import 'package:procopy/payment_page_agency.dart';
import 'package:procopy/paymentpage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IncenseShopAgency extends StatefulWidget {
  const IncenseShopAgency({super.key});

  @override
  State<IncenseShopAgency> createState() => _IncenseShopAgencyState();
}

class _IncenseShopAgencyState extends State<IncenseShopAgency> {
  List<Map<String, dynamic>> allProducts = [];
  List<Map<String, dynamic>> cart = [];
  String selectedCategory = 'All';
  String searchQuery = '';
  bool loading = true;
  bool refreshing = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
    fetchData();
  }

  // ------------------- FETCH SALESMAN PRODUCTS -------------------
  Future<void> fetchData() async {
    setStateIfMounted(() {
      loading = true;
    });

    try {
      final snapshot =
          await FirebaseFirestore.instance.collection("Salesman_product").get();

      final products =
          snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final title =
                (data['Product name'] ??
                        data['product_name'] ??
                        data['name'] ??
                        '')
                    as String;
            final description =
                (data['description'] ?? data['desc'] ?? '') as String;
            final image = (data['image url'] ?? data['image'] ?? '') as String;
            final packing =
                (data['catogery'] ?? data['category'] ?? data['packing'] ?? '')
                    as String;
            final rawPrice = data['price'];
            double price = 0.0;
            if (rawPrice is int)
              price = rawPrice.toDouble();
            else if (rawPrice is double)
              price = rawPrice;
            else if (rawPrice is String) {
              price = double.tryParse(rawPrice) ?? 0.0;
            }

            return <String, dynamic>{
              'id': doc.id,
              'title': title,
              'description': description,
              'image': image,
              'packing': packing,
              'price': price,
              'qty': 1,
            };
          }).toList();

      setStateIfMounted(() {
        allProducts = products;
        loading = false;
      });

      log("Fetched ${allProducts.length} products for Agency view");
    } catch (e, st) {
      log("Error fetching data: $e\n$st");
      setStateIfMounted(() {
        loading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load products: $e')));
    }
  }

  // ------------------- CART MANAGEMENT -------------------
  Future<void> _loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('incense_cart');
      if (saved != null && saved.isNotEmpty) {
        final decoded = json.decode(saved);
        final list = <Map<String, dynamic>>[];
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              list.add(Map<String, dynamic>.from(item as Map));
            }
          }
        }
        setStateIfMounted(() {
          cart = list;
        });
      }
    } catch (e) {
      log('Error loading cart: $e');
    }
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('incense_cart', json.encode(cart));
    } catch (e) {
      log('Error saving cart: $e');
    }
  }

  void addToCart(Map<String, dynamic> product) {
    setStateIfMounted(() {
      final index = cart.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        cart[index]['qty'] = (cart[index]['qty'] ?? 1) + 1;
      } else {
        cart.add({...product, 'qty': 1});
      }
    });
    _saveCart();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product['title']} added to cart')),
    );
  }

  double get total => cart.fold(
    0.0,
    (sum, item) => sum + ((item['price'] ?? 0) * (item['qty'] ?? 1)),
  );

  void clearCart() {
    setStateIfMounted(() => cart.clear());
    _saveCart();
  }

  // ------------------- CART BOTTOM SHEET -------------------
  void openCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Cart',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00838F),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.cyan),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (cart.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No items in cart',
                    style: TextStyle(color: Colors.cyan),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Card(
                        color: Colors.cyan[50],
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              (item['image'] ?? '') as String,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stack) => const Icon(
                                    Icons.image_not_supported,
                                    color: const Color(0xFF00838F),
                                  ),
                            ),
                          ),
                          title: Text(
                            item['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF00838F),
                            ),
                          ),
                          subtitle: Text(
                            '₹${(item['price'] ?? 0).toString()} · ${item['packing'] ?? ''}',
                            style: const TextStyle(color: Colors.cyan),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.remove,
                                  color: const Color(0xFF00838F),
                                ),
                                onPressed: () {
                                  setStateIfMounted(() {
                                    final current = (item['qty'] ?? 1) as int;
                                    if (current > 1) {
                                      item['qty'] = current - 1;
                                    } else {
                                      cart.removeAt(index);
                                    }
                                  });
                                  _saveCart();
                                },
                              ),
                              Text('${item['qty'] ?? 1}'),
                              IconButton(
                                icon: const Icon(Icons.add, color: Colors.cyan),
                                onPressed: () {
                                  setStateIfMounted(() {
                                    item['qty'] = (item['qty'] ?? 1) + 1;
                                  });
                                  _saveCart();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Subtotal',
                    style: TextStyle(
                      color: const Color(0xFF00838F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '₹${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00838F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          cart.isEmpty
                              ? null
                              : () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => (APaymentPage(cartItems: cart)),
                                  ),
                                );
                              },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00838F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('Checkout'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: clearCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF00838F),
                      side: const BorderSide(color: Colors.cyan),
                    ),
                    child: const Text('Clear'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // ------------------- MAIN UI -------------------
  @override
  Widget build(BuildContext context) {
    final filteredProducts =
        allProducts.where((product) {
          final title = (product['title'] ?? '').toString().toLowerCase();
          final packing = (product['packing'] ?? '').toString().toLowerCase();
          final matchesSearch = title.contains(searchQuery.toLowerCase());
          final matchesCategory =
              selectedCategory == 'All' ||
              packing == selectedCategory.toLowerCase();
          return matchesSearch && matchesCategory;
        }).toList();

    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan[700],
        title: const Text('Incense Agency — Product Store'),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: openCartSheet,
              ),
              if (cart.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${cart.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setStateIfMounted(() => refreshing = true);
          await fetchData();
          setStateIfMounted(() => refreshing = false);
        },
        child: Column(
          children: [
            // Search and Filter Bar
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged:
                          (value) => setStateIfMounted(
                            () => searchQuery = value.trim(),
                          ),
                      decoration: InputDecoration(
                        hintText: 'Search incense...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: const Color(0xFF00838F),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: const Color(0xFF00838F),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: selectedCategory,
                    borderRadius: BorderRadius.circular(16),
                    dropdownColor: Colors.white,
                    icon: const Icon(Icons.filter_list, color: Colors.cyan),
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All')),
                      DropdownMenuItem(
                        value: 'box packing',
                        child: Text('Box'),
                      ),
                      DropdownMenuItem(
                        value: 'pouch packing',
                        child: Text('Pouch'),
                      ),
                      DropdownMenuItem(
                        value: 'zipper packing',
                        child: Text('Zipper'),
                      ),
                      DropdownMenuItem(
                        value: 'dhoop sticks',
                        child: Text('Dhoop'),
                      ),
                    ],
                    onChanged:
                        (value) => setStateIfMounted(
                          () => selectedCategory = value ?? 'All',
                        ),
                  ),
                ],
              ),
            ),

            // Content area
            Expanded(
              child:
                  loading
                      ? const Center(
                        child: CircularProgressIndicator(color: Colors.cyan),
                      )
                      : filteredProducts.isEmpty
                      ? ListView(
                        // allow pull-to-refresh when empty
                        children: const [
                          SizedBox(height: 80),
                          Center(
                            child: Text(
                              'No matching products found.',
                              style: TextStyle(color: Colors.cyan),
                            ),
                          ),
                        ],
                      )
                      : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.55,
                            ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final p = filteredProducts[index];
                          final priceStr = (p['price'] ?? 0).toString();
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyan.withOpacity(0.2),
                                  blurRadius: 5,
                                  offset: const Offset(2, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AspectRatio(
                                  aspectRatio: 1, // maintain square ratio
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child:
                                        p['image'] != null &&
                                                (p['image'] as String)
                                                    .isNotEmpty
                                            ? Image.network(
                                              p['image'],
                                              fit:
                                                  BoxFit
                                                      .contain, // show full image
                                              width: double.infinity,
                                              height: double.infinity,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => const Icon(
                                                    Icons.image_not_supported,
                                                    color: Color(0xFF00838F),
                                                    size: 60,
                                                  ),
                                            )
                                            : const Icon(
                                              Icons.image_not_supported,
                                              color: Color(0xFF00838F),
                                              size: 60,
                                            ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  p['title'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF00838F),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p['description'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF00838F),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '₹$priceStr',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF00838F),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ElevatedButton(
                                  onPressed: () => addToCart(p),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00838F),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Buy Now'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  void setStateIfMounted(VoidCallback fn) {
    if (mounted) setState(fn);
  }
}
