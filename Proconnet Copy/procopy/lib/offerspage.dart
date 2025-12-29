import 'package:flutter/material.dart';

class Offer {
  final String title;
  final String description;
  final String validTill;
  final String image;
  final Color color;

  Offer({
    required this.title,
    required this.description,
    required this.validTill,
    required this.image,
    required this.color,
  });
}

class OfferPage extends StatefulWidget {
  const OfferPage({super.key});

  @override
  State<OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends State<OfferPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  final List<Offer> _offers = [
    Offer(
      title: "Summer Sale - Up to 30% OFF!",
      description: "Discounts on premium electronics and accessories.",
      validTill: "Valid till Oct 20, 2025",
      image: "https://cdn-icons-png.flaticon.com/512/929/929422.png",
      color: Colors.amber[200]!,
    ),
    Offer(
      title: "New Client Referral Bonus",
      description: "Refer a client and earn \$50 in credits instantly!",
      validTill: "Valid till Nov 1, 2025",
      image: "https://cdn-icons-png.flaticon.com/512/190/190411.png",
      color: Colors.green[200]!,
    ),
    Offer(
      title: "AI Solutions Early Access",
      description: "Get 20% off for early access to new AI features.",
      validTill: "Valid till Dec 15, 2025",
      image: "https://cdn-icons-png.flaticon.com/512/3135/3135715.png",
      color: Colors.purple[100]!,
    ),
    Offer(
      title: "Holiday Marketing Pack",
      description: "Special festive offers for marketing services.",
      validTill: "Valid till Jan 1, 2026",
      image: "https://cdn-icons-png.flaticon.com/512/888/888879.png",
      color: Colors.orange[200]!,
    ),
  ];

  List<Offer> get filteredOffers {
    final query = _searchQuery.toLowerCase();
    return _offers.where((offer) {
      return offer.title.toLowerCase().contains(query) ||
          offer.description.toLowerCase().contains(query);
    }).toList();
  }

  void _showAddOfferDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AddOfferDialog(
            onAdd: (Offer newOffer) {
              setState(() => _offers.add(newOffer));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(" Offer '${newOffer.title}' added!")),
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan[400],
        title: const Text(
          "Exclusive Offers",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.cyan[400],
        icon: const Icon(Icons.add_card_outlined, color: Colors.white),
        label: const Text("Add Offer", style: TextStyle(color: Colors.white)),
        onPressed: _showAddOfferDialog,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.shade100,
                    blurRadius: 3,
                    spreadRadius: 1,
                    offset: const Offset(1, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                  hintText: "Search offers...",
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.only(top: 8),
                  suffixIcon:
                      _searchQuery.isNotEmpty
                          ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.cyan),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = "");
                            },
                          )
                          : null,
                ),
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
              child:
                  filteredOffers.isEmpty
                      ? const Center(
                        child: Text(
                          "No offers found",
                          style: TextStyle(fontSize: 16, color: Colors.black54),
                        ),
                      )
                      : GridView.builder(
                        itemCount: filteredOffers.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.65,
                            ),
                        itemBuilder: (context, index) {
                          final offer = filteredOffers[index];
                          return OfferCard(offer: offer);
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class OfferCard extends StatelessWidget {
  final Offer offer;

  const OfferCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Viewing: ${offer.title}")));
      },
      child: Container(
        decoration: BoxDecoration(
          color: offer.color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.cyan.shade100,
              blurRadius: 4,
              spreadRadius: 1,
              offset: const Offset(1, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Image.network(
              offer.image,
              height: 60,
              width: 60,
              fit: BoxFit.contain,
              errorBuilder:
                  (context, error, stack) => const Icon(
                    Icons.broken_image,
                    size: 60,
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              offer.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              offer.description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 6),
            Text(
              offer.validTill,
              style: const TextStyle(
                fontSize: 12,
                color: const Color(0xFF00838F),
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan[400],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Redeemed: ${offer.title}")),
                );
              },
              child: const Text(
                "Redeem",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddOfferDialog extends StatefulWidget {
  final Function(Offer) onAdd;

  const AddOfferDialog({super.key, required this.onAdd});

  @override
  State<AddOfferDialog> createState() => _AddOfferDialogState();
}

class _AddOfferDialogState extends State<AddOfferDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _validTillController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();

  Color selectedColor = Colors.cyan[100]!;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add New Offer"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator:
                    (value) => value!.isEmpty ? "Please enter a title" : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
                validator:
                    (value) =>
                        value!.isEmpty ? "Please enter a description" : null,
              ),

              TextFormField(
                controller: _validTillController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Valid Till",
                  suffixIcon: Icon(Icons.calendar_today, color: Colors.cyan),
                ),
                validator:
                    (value) =>
                        value!.isEmpty ? "Please select a validity date" : null,
                onTap: () async {
                  FocusScope.of(context).requestFocus(FocusNode());

                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 7)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: const Color(0xFF00838F),
                            onPrimary: Colors.white,
                            onSurface: Colors.black,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedDate != null) {
                    setState(() {
                      _validTillController.text =
                          "Valid till ${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
                    });
                  }
                },
              ),
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(labelText: "Image URL"),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text("Select Color: "),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap:
                        () => setState(() {
                          selectedColor = Colors.amber[200]!;
                        }),
                    child: CircleAvatar(backgroundColor: Colors.amber[200]),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap:
                        () => setState(() {
                          selectedColor = Colors.green[200]!;
                        }),
                    child: CircleAvatar(backgroundColor: Colors.green[200]),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap:
                        () => setState(() {
                          selectedColor = Colors.purple[100]!;
                        }),
                    child: CircleAvatar(backgroundColor: Colors.purple[100]),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap:
                        () => setState(() {
                          selectedColor = Colors.orange[200]!;
                        }),
                    child: CircleAvatar(backgroundColor: Colors.orange[200]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          child: const Text("Cancel", style: TextStyle(color: Colors.red)),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan[400]),
          child: const Text("Add", style: TextStyle(color: Colors.white)),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newOffer = Offer(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                validTill: _validTillController.text.trim(),
                image:
                    _imageController.text.trim().isEmpty
                        ? "https://cdn-icons-png.flaticon.com/512/929/929422.png"
                        : _imageController.text.trim(),
                color: selectedColor,
              );
              widget.onAdd(newOffer);
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}
