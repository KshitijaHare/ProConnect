import 'package:flutter/material.dart';

class ZipperpScreen extends StatefulWidget {
  const ZipperpScreen({super.key, required String category});

  @override
  State<ZipperpScreen> createState() => _ZipperpScreenState();
}

class _ZipperpScreenState extends State<ZipperpScreen> {
  List<Product> products = [];
  List<Product> filteredProducts = [];
  bool showAvailableOnly = false;
  String sortOption = 'Name';
  String searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  final List<String> productNames = [
    "Divine Aroma Zipper Pouch",
    "Sandalwood Bliss Zipper Pouch",
    "Mogra Magic Zipper Pouch",
    "Kesar Chandan Zipper Pouch",
    "Rose Essence Zipper Pouch",
    "Lavender Calm Zipper Pouch",
  ];

  final List<String> productDescriptions = [
    'Eco-friendly Kraft Paper Zipper Bag ideal for organic and natural products. Durable and biodegradable.',
    'Premium Metallic Foil Zipper Pouch with strong barrier protection for freshness and aroma retention.',
    'Window Zipper Pouch that lets customers see the product inside while maintaining airtight sealing.',
    'Stand-Up Zipper Bag designed for retail display, featuring a resealable closure and moisture protection.',
    'Matte Finish Zipper Pouch for a modern, elegant look — perfect for coffee, tea, or dry fruits.',
    'Transparent Zipper Bag for clear product visibility, easy sealing, and lightweight storage.',
  ];

  final List<String> productImages = [
    'https://i.imgur.com/vZs3OQ1.jpg',
    'https://i.imgur.com/8q7d4ZK.jpg',
    'https://i.imgur.com/HlX4gMn.jpg',
    'https://i.imgur.com/GQFGCfk.jpg',
    'https://i.imgur.com/4a5v3Ad.jpg',
    'https://i.imgur.com/0hUjX1R.jpg',
  ];

  @override
  void initState() {
    super.initState();
    products = _generateProducts();
    _applyFilters();

    _searchController.addListener(() {
      searchQuery = _searchController.text.toLowerCase();
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _generateProducts() {
    return List.generate(
      productNames.length,
      (index) => Product(
        name: productNames[index],
        description: productDescriptions[index],
        price: 25 + index * 15.0,
        inStock: index % 3 != 1,
        imageUrl: productImages[index],
      ),
    );
  }

  void _applyFilters() {
    List<Product> temp = List.from(products);

    if (showAvailableOnly) {
      temp = temp.where((p) => p.inStock).toList();
    }

    if (searchQuery.isNotEmpty) {
      temp =
          temp
              .where(
                (p) =>
                    p.name.toLowerCase().contains(searchQuery) ||
                    p.description.toLowerCase().contains(searchQuery),
              )
              .toList();
    }

    temp.sort((a, b) {
      if (sortOption == 'Price') return a.price.compareTo(b.price);
      if (sortOption == 'Name') return a.name.compareTo(b.name);
      return 0;
    });

    if (mounted) {
      setState(() => filteredProducts = temp);
    }
  }

  void _toggleAvailableOnly() {
    setState(() => showAvailableOnly = !showAvailableOnly);
    _applyFilters();
  }

  void _changeSort(String? option) {
    if (option != null) {
      setState(() => sortOption = option);
      _applyFilters();
    }
  }

  Future<void> _refreshProducts() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      products.shuffle();
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Zipper Pouch Products',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.cyan[700],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(
              showAvailableOnly
                  ? Icons.check_box
                  : Icons.check_box_outline_blank,
              color: Colors.white,
            ),
            tooltip: 'Show Available Only',
            onPressed: _toggleAvailableOnly,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: Colors.white),
            onSelected: _changeSort,
            itemBuilder:
                (context) => const [
                  PopupMenuItem(value: 'Name', child: Text('Sort by Name')),
                  PopupMenuItem(value: 'Price', child: Text('Sort by Price')),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                suffixIcon:
                    searchQuery.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () => _searchController.clear(),
                        )
                        : null,
                hintText: 'Search products...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          // 🧾 Product List
          Expanded(
            child: RefreshIndicator(
              color: const Color(0xFF00838F).withOpacity(0.1),
              onRefresh: _refreshProducts,
              child:
                  filteredProducts.isEmpty
                      ? Center(
                        child: Text(
                          "No matching products found for \"${_searchController.text}\"",
                        ),
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final p = filteredProducts[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(10),

                              // MODIFIED LEADING: Icon instead of Image
                              leading: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.cyan[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons
                                      .folder_zip, // Generic icon for zipper pouches
                                  color: Colors.cyan[700],
                                  size: 30,
                                ),
                              ),

                              // Title: Product Name
                              title: Text(
                                p.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                              // Subtitle: Description
                              subtitle: Text(
                                p.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                              isThreeLine: false,

                              // Trailing: Price and Stock/Add Action
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '₹${p.price.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.deepOrange,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  p.inStock
                                      ? InkWell(
                                        onTap: () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Added ${p.name} to cart',
                                              ),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                            ),
                                          );
                                        },
                                        child: Icon(
                                          Icons.add_shopping_cart,
                                          color: Colors.cyan[700],
                                          size: 24,
                                        ),
                                      )
                                      : const Text(
                                        'Out of Stock',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                ],
                              ),

                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => ProductDetailScreen(product: p),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

class Product {
  final String name;
  final String description;
  final double price;
  final bool inStock;
  final String imageUrl;

  Product({
    required this.name,
    required this.description,
    required this.price,
    required this.inStock,
    required this.imageUrl,
  });
}

// ----------------------------------------------------
// PRODUCT DETAIL PAGE (Unchanged as image is usually desired here)
// ----------------------------------------------------

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(product.name, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.cyan[700],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image (kept here as it's common for detail pages)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product.imageUrl,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Container(
                        height: 250,
                        color: Colors.grey.shade300,
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 60,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Name
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            // Price and Stock Status Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₹${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.deepOrange,
                  ),
                ),
                Text(
                  product.inStock ? 'In Stock' : 'Out of Stock',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        product.inStock ? Colors.green[700] : Colors.red[700],
                  ),
                ),
              ],
            ),
            const Divider(height: 30),

            // Description
            Text(
              product.description,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 40),

            // Add to Cart Button
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.shopping_cart),
                onPressed:
                    product.inStock
                        ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart'),
                            ),
                          );
                        }
                        : null,
                label: Text(product.inStock ? 'ADD TO CART' : 'OUT OF STOCK'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      product.inStock ? Colors.cyan[700] : Colors.grey[400],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
