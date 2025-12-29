import 'dart:io';
import 'package:flutter/material.dart';
import 'package:procopy/features/retailer%20dashboard/create_offer_w_r_.dart';
import 'package:procopy/model/offer_model.dart';

class WholesalerOffersPage extends StatefulWidget {
  const WholesalerOffersPage({super.key, required List offers});

  @override
  State<WholesalerOffersPage> createState() => _WholesalerOffersPageState();
}

class _WholesalerOffersPageState extends State<WholesalerOffersPage> {
  @override
  void initState() {
    super.initState();
    _loadDefaultOffers();
    _updateOfferStatus();
  }

  /// ✅ Load default incense-related offers
  void _loadDefaultOffers() {
    if (offerList.isEmpty) {
      offerList.addAll([
        OfferModel(
          title: "🌼 Rose Divine Offer",
          description:
              "Buy 3 Get 1 Free on all Rose Divine Incense Sticks. Bring home natural floral aroma!",
          validTill: "2025-12-10",
          isActive: true,
          imageUrl:
              "https://th.bing.com/th/id/OIP.BYeguZgM473VTAGzYDLekgHaHa?w=209&h=209&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
          imagePath: '',
          validity: '',
        ),
        OfferModel(
          title: "🌺 Jasmine Bliss Combo",
          description:
              "Get 20% off on every pack of Jasmine Bliss Incense Sticks. Perfect for meditation and calm evenings.",
          validTill: "2025-11-25",
          isActive: true,
          imageUrl:
              "https://th.bing.com/th/id/OIP.MQ5Ls3UWsCWPr67aIKQhOQHaHa?w=194&h=194&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
          imagePath: '',
          validity: '',
        ),
        OfferModel(
          title: "🔥 Temple Sandal Premium Deal",
          description:
              "Flat 30% OFF on Temple Sandal Premium Incense. A divine touch for every prayer.",
          validTill: "2025-12-01",
          isActive: true,
          imageUrl:
              "https://th.bing.com/th/id/OIP.P70kojn2mIoAZ8cEOCxtfwHaHa?w=164&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
          imagePath: '',
          validity: '',
        ),
        OfferModel(
          title: "🌿 Lemongrass Fresh Offer",
          description:
              "Buy any 2 Lemongrass Fresh Incense packs and get 10% cashback instantly!",
          validTill: "2025-11-28",
          isActive: true,
          imageUrl:
              "https://th.bing.com/th/id/OIP.U0eGuH4KVT_e-Ttm_U3r4AHaHa?w=179&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
          imagePath: '',
          validity: '',
        ),
        OfferModel(
          title: "💫 Mystic Oud Deluxe Offer",
          description:
              "Get 15% OFF on Mystic Oud Deluxe Incense. Rich aroma for a luxurious ambiance.",
          validTill: "2025-12-05",
          isActive: true,
          imageUrl:
              "https://th.bing.com/th?q=Incense+Sticks+Box+Template&w=120&h=120&c=1&rs=1&qlt=70&o=7&cb=1&dpr=1.3&pid=InlineBlock&rm=3&mkt=en-IN&cc=IN&setlang=en&adlt=moderate&t=1&mw=247",
          imagePath: '',
          validity: '',
        ),
      ]);
    }
  }

  void _updateOfferStatus() {
    for (var offer in offerList) {
      final validDate = DateTime.tryParse(offer.validTill);
      if (validDate != null && validDate.isBefore(DateTime.now())) {
        offer.isActive = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeOffers = offerList.where((o) => o.isActive).toList();
    final pastOffers = offerList.where((o) => !o.isActive).toList();

    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        title: const Text("My Offers"),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF00838F), Colors.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00838F),
        child: const Icon(Icons.add, size: 28, color: Colors.white),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateOfferPage(offers: []),
            ),
          );
          setState(() {
            _updateOfferStatus();
          });
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (activeOffers.isNotEmpty) ...[
              const Text(
                "✨ Active Offers",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                ),
              ),
              const SizedBox(height: 10),
              ...activeOffers.map((offer) => _offerCard(offer, true)).toList(),
              const SizedBox(height: 20),
            ],
            if (pastOffers.isNotEmpty) ...[
              const Text(
                "🕓 Past Offers",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 10),
              ...pastOffers.map((offer) => _offerCard(offer, false)).toList(),
            ],
          ],
        ),
      ),
    );
  }

  /// 🔹 New modern left-right layout offer card
  Widget _offerCard(OfferModel offer, bool active) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: active ? Colors.cyan.shade100 : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.shade200.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Side - Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child:
                (offer.imageUrl != null && offer.imageUrl!.startsWith('/'))
                    ? Image.file(
                      File(offer.imageUrl!),
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                    )
                    : Image.network(
                      offer.imageUrl ?? '',
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (context, error, stackTrace) => Container(
                            height: 100,
                            width: 100,
                            color: Colors.grey.shade200,
                            child: const Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                              size: 40,
                            ),
                          ),
                    ),
          ),
          const SizedBox(width: 12),

          // Right Side - Offer Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "🔥 OFFER",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  offer.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  offer.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Valid till: ${offer.validTill}",
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),

          // Delete button
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              setState(() {
                offerList.remove(offer);
              });
            },
          ),
        ],
      ),
    );
  }
}
