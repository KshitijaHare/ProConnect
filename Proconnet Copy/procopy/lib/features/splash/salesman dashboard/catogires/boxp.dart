import 'package:flutter/material.dart';

class BoxPScreen extends StatefulWidget {
  const BoxPScreen({super.key, required String category});

  @override
  State<BoxPScreen> createState() => _BoxPScreenState();
}

class _BoxPScreenState extends State<BoxPScreen> {
  List<Product> products = [];
  List<Product> filteredProducts = [];
  bool showAvailableOnly = false;
  String sortOption = 'Name';
  String searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  final List<String> productNames = [
    'Sandalwood Incense Sticks',
    'Mogra Incense Sticks',
    'Kesar Chandan Incense Sticks',
    'Rose Bliss Incense Sticks',
    'Lavender Calm Incense Sticks',
    'Pine Forest Incense Sticks',
    'Black Forest Incense Sticks',
    'White Forest Incense Sticks',
    'Aroma Divine Incense Sticks',
    'Kasturi Incense Sticks',
  ];

  final List<String> productDescriptions = [
    'Experience the timeless fragrance of pure sandalwood that soothes the mind and promotes peace.',
    'Infused with the sweet floral aroma of fresh Mogra blossoms for a divine atmosphere.',
    'A royal combination of Kesar and Chandan for a rich, calming fragrance.',
    'Delicate rose petals scent that spreads love, warmth, and positivity.',
    'Soft lavender notes that bring calmness and balance to your space.',
    'Inspired by pine forests — a fresh and earthy fragrance for nature lovers.',
    'Bold and deep forest aroma that adds a touch of mystic serenity.',
    'A smooth and refreshing scent that radiates purity and calm.',
    'A divine blend of natural oils for a soulful and fragrant experience.',
    'Traditional Kasturi scent with warm, earthy undertones for deep relaxation.',
  ];

  final List<String> productImages = [
    'https://i.imgur.com/bD5g7zC.jpg', // Sandalwood
    'https://i.imgur.com/V8d9DqF.jpg', // Mogra
    'https: //i.imgur.com/Fp8lXWf.jpg', // Kesar Chandan
    'https://i.imgur.com/EVlKhbq.jpg', // Rose Bliss
    'https://i.imgur.com/VlU1SnY.jpg', // Lavender Calm
    'https://i.imgur.com/AqgLMLQ.jpg', // Pine Forest
    'https://i.imgur.com/EpA0wuv.jpg', // Black Forest
    'https://i.imgur.com/DN8ujfM.jpg', // White Forest
    'https://i.imgur.com/XmI5G3m.jpg', // Aroma Divine
    'https://i.imgur.com/tWlAiqP.jpg', // Kasturi
  ];

  @override
  void initState() {
    super.initState();
    products = _generateProducts();
    _applyFilters();
    _searchController.addListener(_onSearchChanged);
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
        price: (2.5 + index / 10) * 100,
        inStock: index % 3 != 0,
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
                    p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                    p.description.toLowerCase().contains(
                      searchQuery.toLowerCase(),
                    ),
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

  void _onSearchChanged() {
    searchQuery = _searchController.text;
    _applyFilters();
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Incense Stick Collection'),
        backgroundColor: Colors.cyan[700],
        foregroundColor: Colors.white,
        elevation: 0,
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
                (context) => [
                  const PopupMenuItem(
                    value: 'Name',
                    child: Text('Sort by Name'),
                  ),
                  const PopupMenuItem(
                    value: 'Price',
                    child: Text('Sort by Price'),
                  ),
                ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search incense sticks...',
                prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                suffixIcon:
                    searchQuery.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            FocusScope.of(context).unfocus();
                          },
                        )
                        : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.cyan),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.cyan.shade700, width: 2),
                ),
                filled: true,
                fillColor: Colors.cyan[50],
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              color: const Color(0xFF00838F),
              onRefresh: _refreshProducts,
              child:
                  filteredProducts.isEmpty
                      ? Center(
                        child: Text(
                          'No incense sticks found for "$searchQuery".',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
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
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                            child: ListTile(
                              onTap: () => _showProductDetails(context, p),

                              // MODIFIED LEADING: Icon instead of Image
                              leading: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color:
                                      Colors
                                          .cyan[100], // Light background for the icon
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons
                                      .local_florist, // Generic icon for incense sticks
                                  color: Colors.cyan[700],
                                  size: 30,
                                ),
                              ),

                              // Title: Name and Price
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '₹${p.price.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepOrange,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),

                              // Subtitle: Description
                              subtitle: Text(
                                p.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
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

  void _showProductDetails(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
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
// PRODUCT DETAIL PAGE (Unchanged)
// ----------------------------------------------------

class ProductDetailPage extends StatelessWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: Colors.cyan[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image (kept here, as detail page usually has specific images)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  product.imageUrl,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) => Container(
                        height: 250,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Product Name
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            // Price Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Unit Price:',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
                Text(
                  '₹${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Description Header
            const Text(
              'Description:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF00838F),
              ),
            ),
            const SizedBox(height: 8),

            // Description Body
            Text(
              product.description,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            // Stock Status
            Row(
              children: [
                Icon(
                  product.inStock ? Icons.check_circle : Icons.cancel,
                  color: product.inStock ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  product.inStock ? 'In Stock' : 'Out of Stock',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: product.inStock ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Add to Cart Button (Bottom Action)
            Center(
              child: ElevatedButton.icon(
                onPressed:
                    product.inStock
                        ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Added ${product.name} to cart'),
                            ),
                          );
                        }
                        : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(product.inStock ? 'ADD TO CART' : 'OUT OF STOCK'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      product.inStock ? Colors.cyan[600] : Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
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
