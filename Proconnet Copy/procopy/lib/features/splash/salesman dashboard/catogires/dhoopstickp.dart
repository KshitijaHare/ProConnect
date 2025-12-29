import 'package:flutter/material.dart';

class DhoopstickpScreen extends StatefulWidget {
  final String category;

  const DhoopstickpScreen({super.key, required this.category});

  @override
  State<DhoopstickpScreen> createState() => _DhoopstickpScreenState();
}

class _DhoopstickpScreenState extends State<DhoopstickpScreen> {
  final TextEditingController searchController = TextEditingController();
  late List<Product> allProducts;
  late List<Product> filteredProducts;

  final List<Product> dhoopProducts = [
    Product(
      name: 'Sandalwood Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2020/03/12/09/32/sandalwood-4924778_1280.jpg',
      description:
          'Classic sandalwood aroma that calms your senses and purifies your home.',
      details:
          'Sandalwood Dhoop is crafted using pure sandalwood powder and essential oils. It creates a serene atmosphere ideal for meditation, pooja, and mental relaxation.',
    ),
    Product(
      name: 'Mogra Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2020/03/06/21/32/jasmine-4905530_1280.jpg',
      description:
          'Sweet floral fragrance of mogra that refreshes your home and soul.',
      details:
          'Mogra Dhoop is made from natural jasmine extracts, bringing a soothing and refreshing aroma that uplifts mood and purifies your environment.',
    ),
    Product(
      name: 'Kesar Chandan Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2016/03/27/19/52/incense-1284980_1280.jpg',
      description:
          'A royal combination of saffron and sandalwood for a divine ambiance.',
      details:
          'Kesar Chandan Dhoop blends the richness of kesar and the tranquility of chandan, perfect for temples, homes, and special occasions to invite peace and prosperity.',
    ),
    Product(
      name: 'Rose Bliss Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2015/03/26/09/41/rose-690287_1280.jpg',
      description:
          'Fresh rose fragrance that brings love, calmness, and harmony.',
      details:
          'Infused with pure rose petals, Rose Bliss Dhoop spreads a romantic and soothing fragrance. Ideal for relaxation, prayers, or peaceful evenings.',
    ),
    Product(
      name: 'Lavender Calm Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2017/08/06/22/01/lavender-2593015_1280.jpg',
      description:
          'Relaxing lavender aroma that relieves stress and promotes better sleep.',
      details:
          'Lavender Calm Dhoop is perfect for yoga, meditation, or bedtime rituals. Made with natural lavender essence to create a calm and stress-free environment.',
    ),
    Product(
      name: 'Pine Forest Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2018/03/02/09/13/forest-3198684_1280.jpg',
      description:
          'Fresh pine fragrance that fills your space with forest-like energy.',
      details:
          'Inspired by mountain pine trees, this dhoop refreshes your surroundings and enhances focus. Ideal for morning prayers or workspace freshness.',
    ),
    Product(
      name: 'Black Forest Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2016/11/29/13/20/fog-1868417_1280.jpg',
      description:
          'Deep and woody aroma that creates a mystical and peaceful vibe.',
      details:
          'Black Forest Dhoop brings the essence of dense woods and natural calmness. Perfect for meditation, grounding, and introspection.',
    ),
    Product(
      name: 'White Forest Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2020/03/09/08/50/forest-4915688_1280.jpg',
      description:
          'Refreshing scent of morning woods that brings clarity and peace.',
      details:
          'With subtle woody and floral tones, White Forest Dhoop purifies the air and uplifts your spirit, ideal for early morning use.',
    ),
    Product(
      name: 'Aroma Divine Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2019/09/21/12/51/incense-4494174_1280.jpg',
      description:
          'A heavenly blend of natural herbs that soothes your mind and soul.',
      details:
          'Aroma Divine Dhoop is made using traditional ayurvedic methods combining herbs, wood powder, and oils for a balanced, spiritual aroma.',
    ),
    Product(
      name: 'Kasturi Dhoop',
      imageUrl:
          'https://cdn.pixabay.com/photo/2017/06/02/18/24/incense-2360458_1280.jpg',
      description:
          'Musky kasturi fragrance that strengthens focus and purifies energy.',
      details:
          'Kasturi Dhoop has a strong, divine scent that removes negativity and enhances spiritual connection. Commonly used in temples and rituals.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    allProducts = dhoopProducts;
    filteredProducts = List.from(allProducts);
    searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterProducts() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredProducts =
          query.isEmpty
              ? List.from(allProducts)
              : allProducts
                  .where(
                    (product) =>
                        product.name.toLowerCase().contains(query) ||
                        product.description.toLowerCase().contains(query),
                  )
                  .toList();
    });
  }

  Future<void> _refreshProducts() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      allProducts.shuffle();
      _filterProducts(); // Re-apply filter in case a query is active
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.grey[50], // Set main background to light grey/white
      appBar: AppBar(
        title: Text(
          widget.category,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.cyan[700], // Deeper cyan for AppBar
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Products',
            onPressed: () {
              _refreshProducts();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Product list refreshed')),
              );
            },
          ),
        ],
        // Removed bottom property to place search bar in the body
      ),
      body: Column(
        children: [
          // 🔍 Search Bar (Moved to body)
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search dhoop products...',
                prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                suffixIcon:
                    searchController.text.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: searchController.clear,
                        )
                        : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    10,
                  ), // Slightly less round than before
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 10,
                ),
              ),
            ),
          ),

          // 📜 Product List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshProducts,
              color: Colors.cyan[700],
              child:
                  filteredProducts.isEmpty
                      ? Center(
                        child: Text(
                          "No products found for \"${searchController.text}\"",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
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
                          final product = filteredProducts[index];
                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(
                              bottom: 12,
                            ), // Reduced margin
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(
                                12,
                              ), // Reduced padding slightly
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  product.imageUrl,
                                  width: 70, // Slightly larger image
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) => Container(
                                        width: 70,
                                        height: 70,
                                        color: Colors.grey.shade300,
                                        child: const Icon(
                                          Icons.image_not_supported,
                                          color: Colors.grey,
                                        ),
                                      ),
                                ),
                              ),
                              title: Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                product.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                color: const Color(0xFF00838F),
                                size: 18,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            ProductDetailPage(product: product),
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
  final String imageUrl;
  final String description;
  final String details;

  Product({
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.details,
  });
}

// -------------------------------------------------------------------------
// PRODUCT DETAIL PAGE (Refined for better presentation)
// -------------------------------------------------------------------------

class ProductDetailPage extends StatelessWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.white, // Use pure white for detail page background
      appBar: AppBar(
        title: Text(product.name, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.cyan[700],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🖼 Product Image
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    product.imageUrl,
                    height: 250, // Slightly increased height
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

              // 🏷 Product Name
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),

              // 📝 Short Description (As subtitle for quick context)
              Text(
                product.description,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const Divider(height: 30),

              // 📜 Detailed Description
              Text(
                'Product Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.cyan[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.details,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.justify,
              ),

              const SizedBox(height: 30),

              // 🛒 Example Action Button
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Added ${product.name} to cart/wishlist.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Add to Cart',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan[700],
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
