import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OffersPageByCategory extends StatefulWidget {
  @override
  _OffersPageByCategoryState createState() => _OffersPageByCategoryState();
}

class _OffersPageByCategoryState extends State<OffersPageByCategory>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final Map<String, List<Map<String, String>>> offersByCategory = {
    'Beverages': [
      {
        'productImage':
            'https://images.unsplash.com/photo-1510626176961-4b57d4fbad03?w=800',
        'title': 'Coffee Special Offer',
        'discount': '10%',
        'price': '\$50',
      },
      {
        'productImage':
            'https://images.unsplash.com/photo-1613470209377-43e4f7d1bbd5?w=800',
        'title': 'Juice Discount',
        'discount': '5%',
        'price': '\$30',
      },
    ],
    'Snacks': [
      {
        'productImage':
            'https://images.unsplash.com/photo-1585238342025-78d387f4a707?w=800',
        'title': 'Chips Sale',
        'discount': '15%',
        'price': '\$20',
      },
      {
        'productImage':
            'https://images.unsplash.com/photo-1611523482379-6c1b36e6bb76?w=800',
        'title': 'Cookies Offer',
        'discount': '12%',
        'price': '\$25',
      },
    ],
    'Groceries': [
      {
        'productImage':
            'https://images.unsplash.com/photo-1585238342025-78d387f4a707?w=800',
        'title': 'Rice Offer',
        'discount': '8%',
        'price': '\$40',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: offersByCategory.keys.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget buildOfferCard(Map<String, String> offer) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 6,
            offset: Offset(2, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            offer['productImage']!,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(
          offer['title']!,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Discount: ${offer['discount']}',
                style: TextStyle(color: Colors.green.shade700),
              ),
              Text(
                'Price: ${offer['price']}',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
          ),
        ),
        trailing: Wrap(
          spacing: 8,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.orangeAccent),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = offersByCategory.keys.toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          'Offers by Category',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A90E2), Color(0xFF007AFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: Colors.white,
          ),
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.white,
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          tabs: categories.map((cat) => Tab(text: cat)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children:
            categories.map((category) {
              final offers = offersByCategory[category]!;

              if (offers.isEmpty) {
                return Center(
                  child: Text(
                    'No offers available',
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
                );
              }

              return ListView.builder(
                itemCount: offers.length,
                itemBuilder: (context, index) {
                  return buildOfferCard(offers[index]);
                },
              );
            }).toList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
        onPressed: () {},
        label: Text("Add Offer"),
        icon: Icon(Icons.add),
      ),
    );
  }
}
