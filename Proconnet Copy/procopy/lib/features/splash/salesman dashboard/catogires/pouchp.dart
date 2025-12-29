import 'package:flutter/material.dart';

class PouchpScreen extends StatefulWidget {
  final String category;
  const PouchpScreen({super.key, required this.category});

  @override
  State<PouchpScreen> createState() => _PouchpScreenState();
}

class _PouchpScreenState extends State<PouchpScreen> {
  List<Product> products = [];
  List<Product> filteredProducts = [];
  bool showAvailableOnly = false;
  String sortOption = 'Name';
  final TextEditingController searchController = TextEditingController();

  // 🔹 Incense pouch product names
  final List<String> productNames = [
    'Sandalwood Pouch',
    'Mogra Pouch',
    'Kesar Chandan Pouch',
    'Rose Bliss Pouch',
    'Lavender Calm Pouch',
    'Pine Forest Pouch',
    'Black Forest Pouch',
    'White Forest Pouch',
    'Aroma Divine Pouch',
    'Kasturi Pouch',
  ];

  // 🔹 Image URLs for each product
  final List<String> productImages = [
    'https://cdn.pixabay.com/photo/2020/03/12/09/32/sandalwood-4924778_1280.jpg',
    'https://cdn.pixabay.com/photo/2020/03/06/21/32/jasmine-4905530_1280.jpg',
    'https://cdn.pixabay.com/photo/2016/03/27/19/52/incense-1284980_1280.jpg',
    'https://cdn.pixabay.com/photo/2015/03/26/09/41/rose-690287_1280.jpg',
    'https://cdn.pixabay.com/photo/2017/08/06/22/01/lavender-2593015_1280.jpg',
    'https://cdn.pixabay.com/photo/2018/03/02/09/13/forest-3198684_1280.jpg',
    'https://cdn.pixabay.com/photo/2016/11/29/13/20/fog-1868417_1280.jpg',
    'https://cdn.pixabay.com/photo/2020/03/09/08/50/forest-4915688_1280.jpg',
    'https://cdn.pixabay.com/photo/2019/09/21/12/51/incense-4494174_1280.jpg',
    'https://cdn.pixabay.com/photo/2017/06/02/18/24/incense-2360458_1280.jpg',
  ];

  // 🔹 Short descriptions
  final List<String> productDescriptions = [
    'Aromatic sandalwood pouch for calming fragrance.',
    'Floral mogra pouch for divine freshness.',
    'Royal blend of saffron and sandalwood.',
    'Refreshing rose-scented pouch for daily peace.',
    'Lavender pouch to relieve stress and enhance relaxation.',
    'Woody pine forest aroma to energize your mood.',
    'Deep, spiritual aroma with earthy forest tones.',
    'Pure and refreshing white forest essence.',
    'Balanced natural blend for spiritual upliftment.',
    'Traditional musky kasturi aroma for purification.',
  ];

  @override
  void initState() {
    super.initState();
    products = _generateProducts();
    // Use _applyFilters to set the initial filteredProducts and apply sorting/availability
    _applyFilters();
    searchController.addListener(_filterProducts);
  }

  List<Product> _generateProducts() {
    return List.generate(
      productNames.length,
      (index) => Product(
        name: productNames[index],
        price: 49.99 + (index * 5.5),
        inStock: index % 2 == 0,
        imageUrl: productImages[index],
        description: productDescriptions[index],
      ),
    );
  }

  void _applyFilters() {
    List<Product> temp = List.from(products);

    // 1. Filter by availability
    if (showAvailableOnly) temp = temp.where((p) => p.inStock).toList();

    // 2. Filter by search query (using searchController.text)
    final query = searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      temp =
          temp.where((p) {
            final name = p.name.toLowerCase();
            final desc = p.description.toLowerCase();
            return name.contains(query) || desc.contains(query);
          }).toList();
    }

    // 3. Sort
    temp.sort((a, b) {
      if (sortOption == 'Price') return a.price.compareTo(b.price);
      if (sortOption == 'Name') return a.name.compareTo(b.name);
      return 0;
    });

    setState(() => filteredProducts = temp);
  }

  // Simplified search method to only call _applyFilters
  void _filterProducts() {
    _applyFilters();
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
      // Clear search controller on refresh
      searchController.clear();
      _applyFilters();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Changed background for better contrast
      appBar: AppBar(
        title: Text(
          widget.category,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.cyan[700], // Darker cyan for AppBar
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search pouch products...',
                prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                suffixIcon:
                    searchController.text.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            searchController.clear();
                            FocusScope.of(context).unfocus();
                          },
                        )
                        : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: Colors.cyan[700],
        onRefresh: _refreshProducts,
        child:
            filteredProducts.isEmpty
                ? Center(
                  child: Text(
                    'No products found for "${searchController.text}".',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
                : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final p = filteredProducts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 3,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),

                        // Leading: Image (Unchanged)
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            p.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.image_not_supported),
                                ),
                          ),
                        ),

                        // Title: Product Name
                        title: Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        // Subtitle: Description (Cleaned up)
                        subtitle: Text(
                          p.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),

                        // Trailing: Price and Add to Cart Icon (Refactored)
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Price Display
                            Text(
                              '₹${p.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.brown,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Add to Cart Icon/Out of Stock Text
                            p.inStock
                                ? InkWell(
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${p.name} added to cart',
                                        ),
                                        behavior: SnackBarBehavior.floating,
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
                              builder: (_) => ProductDetailPage(product: p),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
      ),
    );
  }
}

class Product {
  final String name;
  final double price;
  final bool inStock;
  final String imageUrl;
  final String description;

  Product({
    required this.name,
    required this.price,
    required this.inStock,
    required this.imageUrl,
    required this.description,
  });
}

class ProductDetailPage extends StatelessWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Changed background for consistency
      appBar: AppBar(
        title: Text(product.name, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.cyan[700],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    product.imageUrl,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Name
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Price
              Text(
                '₹${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.brown,
                ),
              ),
              const SizedBox(height: 10),

              // Stock Status
              Text(
                product.inStock ? 'In Stock' : 'Out of Stock',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: product.inStock ? Colors.green[700] : Colors.red[700],
                ),
              ),
              const Divider(height: 20),

              // Description
              Text(
                product.description,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),

              const SizedBox(height: 30),

              // Add to Cart Button
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed:
                      product.inStock
                          ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${product.name} added to cart!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                          : null,
                  icon: const Icon(Icons.shopping_cart),
                  label: Text(product.inStock ? 'Add to Cart' : 'Out of Stock'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
