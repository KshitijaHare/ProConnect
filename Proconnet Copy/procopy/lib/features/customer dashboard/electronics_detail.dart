import 'package:flutter/material.dart';
//import 'package:flutter_finalproject/cart_page.dart';
import 'package:procopy/features/customer%20dashboard/cart_page.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ElectronicCustmDetailpage(
        productName: 'Laptop',
        productImage:
            'https://m.media-amazon.com/images/I/61RHFN8p2NL._SL1500_.jpg',
        productPrice: 129,
      ),
    ),
  );
}

class ElectronicCustmDetailpage extends StatefulWidget {
  final String productName;
  final String productImage;
  final int productPrice;

  const ElectronicCustmDetailpage({
    super.key,
    required this.productName,
    required this.productImage,
    required this.productPrice,
  });

  @override
  State<ElectronicCustmDetailpage> createState() =>
      _ElectronicCustmDetailpageState();
}

class _ElectronicCustmDetailpageState extends State<ElectronicCustmDetailpage> {
  bool showCompareSection = false;

  final List<Map<String, dynamic>> platforms = [
    {
      "platform": "Amazon",
      "price": 120000,
      "color": Colors.orange,
      "logo": Icons.shopping_cart,
      "url": "https://www.amazon.in/s?k=laptop",
    },
    {
      "platform": "Flipkart",
      "price": 52005,
      "color": Colors.blue,
      "logo": Icons.local_mall,
      "url": "https://www.flipkart.com/search?q=laptop",
    },
    {
      "platform": "Meesho",
      "price": 70000,
      "color": Colors.purple,
      "logo": Icons.shopping_bag,
      "url": "https://www.meesho.com/search?q=laptop",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Electronics'),
        backgroundColor: Colors.cyan.shade800,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Center(
              child: Image.network(
                widget.productImage,
                height: 250,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 12),

            // Product Title
            Text(
              widget.productName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            // Rating Row
            Row(
              children: const [
                Icon(Icons.star, color: const Color(0xFF00838F), size: 20),
                Icon(Icons.star, color: const Color(0xFF00838F), size: 20),
                Icon(Icons.star, color: const Color(0xFF00838F), size: 20),
                Icon(Icons.star, color: const Color(0xFF00838F), size: 20),
                Icon(Icons.star_half, color: const Color(0xFF00838F), size: 20),
                SizedBox(width: 8),
                Text('4.4 (619 ratings)', style: TextStyle(color: Colors.grey)),
              ],
            ),

            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                "Proconnect CHOICE",
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),

            const SizedBox(height: 16),

            // Price Section
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${widget.productPrice}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'M.R.P: ₹${(widget.productPrice + 20)}',
                  style: TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '-15%',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Text(
              'Inclusive of all taxes',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),

            // Delivery Info
            Row(
              children: const [
                Icon(Icons.local_shipping, color: Colors.green),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Free and Fast delivery by Today 4 PM – 6 PM on orders over ₹499.',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ------------------- COMPARE PRICE BUTTON -------------------
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    showCompareSection = !showCompareSection;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  showCompareSection
                      ? "Hide Price Comparison"
                      : "Compare Price Across Platforms",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ------------------- DYNAMIC PRICE COMPARISON SECTION -------------------
            if (showCompareSection) ...[
              const SizedBox(height: 10),
              const Text(
                "Available Prices:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              for (var p in platforms)
                _buildPlatformCard(
                  context: context,
                  platformName: p["platform"],
                  price: p["price"],
                  color: p["color"],
                  logo: p["logo"],
                  url: p["url"],
                ),
            ],

            const SizedBox(height: 30),

            // ------------------- ADD TO CART BUTTON -------------------
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => CartPage(
                            productName: widget.productName,
                            productImage: widget.productImage,
                            productPrice: widget.productPrice,
                          ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Add to Cart',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ------------------- BUY NOW BUTTON -------------------
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => CartPage(
                            productName: widget.productName,
                            productImage: widget.productImage,
                            productPrice: widget.productPrice,
                          ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Buy Now',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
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

  // ------------------- PLATFORM CARD WIDGET -------------------
  Widget _buildPlatformCard({
    required BuildContext context,
    required String platformName,
    required int price,
    required Color color,
    required IconData logo,
    required String url,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(logo, color: color),
        ),
        title: Text(
          platformName,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        subtitle: Text("Price: ₹$price"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // ✅ Open link inside app (WebView)
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WebViewPage(title: platformName, url: url),
            ),
          );
        },
      ),
    );
  }
}

// ==================== WEBVIEW PAGE ====================
class WebViewPage extends StatefulWidget {
  final String title;
  final String url;

  const WebViewPage({super.key, required this.title, required this.url});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (_) {
                setState(() => isLoading = false);
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.cyan.shade800,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading)
            const Center(child: CircularProgressIndicator(color: Colors.cyan)),
        ],
      ),
    );
  }
}
