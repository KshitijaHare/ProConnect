import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SalesmenScreen extends StatefulWidget {
  const SalesmenScreen({super.key});

  @override
  State<SalesmenScreen> createState() => _SalesmenScreenState();
}

class _SalesmenScreenState extends State<SalesmenScreen>
    with SingleTickerProviderStateMixin {
  static const Color _primaryColor = Color(0xFF00838F);
  final List<String> _allProducts = const [
    'Box Packing',
    'Pouch Packing',
    'Zipper Pouch',
    'Dhoop Sticks',
  ];

  List<Map<String, dynamic>> _salesmenList = [];
  List<Map<String, dynamic>> _filteredSalesmen = [];
  final TextEditingController _searchController = TextEditingController();

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    fetchSalesmen();
    _searchController.addListener(_onSearchChanged);

    // Animation setup
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchSalesmen() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('Salesmen').get();

    final loadedSalesmen =
        snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'name': data['name'] ?? '',
            'salesmen ID': data['salesmen ID'] ?? '',
            'totalOrders':
                data['totalOrders'] is int
                    ? data['totalOrders']
                    : int.tryParse(data['totalOrders']?.toString() ?? '0') ?? 0,
            'revenue':
                data['revenue'] is num
                    ? (data['revenue'] as num).toDouble()
                    : double.tryParse(data['revenue']?.toString() ?? '0.0') ??
                        0.0,
            'products':
                data['products'] == null
                    ? <String>[]
                    : List<String>.from(data['products']),
          };
        }).toList();

    setState(() {
      _salesmenList = loadedSalesmen;
      _filteredSalesmen = loadedSalesmen;
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSalesmen =
          _salesmenList.where((salesman) {
            final name = salesman['name']?.toLowerCase() ?? '';
            final id = salesman['salesmen ID']?.toLowerCase() ?? '';
            return name.contains(query) || id.contains(query);
          }).toList();
    });
  }

  Future<void> _addOrEditSalesman({Map<String, dynamic>? existing}) async {
    final nameController = TextEditingController(text: existing?['name'] ?? '');
    final idController = TextEditingController(
      text: existing?['salesmen ID'] ?? '',
    );
    final ordersController = TextEditingController(
      text: existing != null ? existing['totalOrders'].toString() : '',
    );
    final revenueController = TextEditingController(
      text: existing != null ? existing['revenue'].toString() : '',
    );
    List<String> selectedProducts =
        existing != null ? List<String>.from(existing['products'] ?? []) : [];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AnimatedPadding(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      existing == null ? 'Add Salesman' : 'Edit Salesman',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(nameController, 'Name'),
                    _buildTextField(idController, 'Salesmen ID'),
                    _buildTextField(
                      ordersController,
                      'Total Orders',
                      keyboardType: TextInputType.number,
                    ),
                    _buildTextField(
                      revenueController,
                      'Revenue (₹)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Products:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children:
                          _allProducts.map((product) {
                            final isSelected = selectedProducts.contains(
                              product,
                            );
                            return FilterChip(
                              label: Text(product),
                              selected: isSelected,
                              selectedColor: _primaryColor,
                              labelStyle: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (selected) {
                                setModalState(() {
                                  if (selected) {
                                    selectedProducts.add(product);
                                  } else {
                                    selectedProducts.remove(product);
                                  }
                                });
                              },
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final data = {
                          'name': nameController.text.trim(),
                          'salesmen ID': idController.text.trim(),
                          'totalOrders':
                              int.tryParse(ordersController.text) ?? 0,
                          'revenue':
                              double.tryParse(revenueController.text) ?? 0.0,
                          'products': selectedProducts,
                        };
                        log('salesman data: $data');

                        if (existing == null) {
                          await FirebaseFirestore.instance
                              .collection('Salesmen')
                              .add(data);
                        } else {
                          await FirebaseFirestore.instance
                              .collection('Salesmen')
                              .doc(existing['id'])
                              .update(data);
                        }

                        await fetchSalesmen();
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 24,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.save),
                      label: Text(existing == null ? 'Add' : 'Update'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _primaryColor.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: _primaryColor, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(int index) async {
    final salesman = _filteredSalesmen[index];
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Salesman'),
            content: const Text(
              'Are you sure you want to delete this salesman?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('Salesmen')
                      .doc(salesman['id'])
                      .delete();
                  await fetchSalesmen();
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildEarningsCard() {
    final totalRevenue = _filteredSalesmen.fold<double>(
      0.0,
      (sum, s) => sum + (s['revenue'] ?? 0.0),
    );

    final totalOrders = _filteredSalesmen.fold<int>(
      0,
      (sum, s) => sum + ((s['totalOrders'] ?? 0) as num).toInt(),
    );

    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 500),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryColor.withOpacity(0.8), Colors.teal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _primaryColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Earnings Summary",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Total Salesmen: ${_filteredSalesmen.length}",
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              "Total Orders: $totalOrders",
              style: const TextStyle(color: Colors.white),
            ),
            Text(
              "Total Revenue: ₹ ${totalRevenue.toStringAsFixed(2)}",
              style: const TextStyle(color: Colors.yellowAccent),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Salesmen'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0097A7), Color(0xFF004D40)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
            children: [
              // Illustration Banner
              Container(
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://cdn-icons-png.flaticon.com/512/3211/3211120.png',
                    ),
                    fit: BoxFit.contain,
                  ),
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              const SizedBox(height: 16),
              _buildEarningsCard(),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search by name or ID...',
                  hintStyle: const TextStyle(color: Colors.white70),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_salesmenList.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              else if (_filteredSalesmen.isEmpty)
                const Center(
                  child: Text(
                    'No salesmen match your search.',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              else
                ..._filteredSalesmen.map((salesman) {
                  final productsAssigned =
                      (salesman['products'] as List<dynamic>?)?.join(', ') ??
                      '';
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: Card(
                      elevation: 5,
                      shadowColor: _primaryColor.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _primaryColor.withOpacity(0.15),
                          child: const Icon(
                            Icons.person,
                            color: _primaryColor,
                            size: 26,
                          ),
                        ),
                        title: Text(
                          salesman['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'ID: ${salesman['salesmen ID']}\nOrders: ${salesman['totalOrders']} | ₹${(salesman['revenue'] ?? 0.0).toStringAsFixed(2)}\nProducts: $productsAssigned',
                          style: const TextStyle(height: 1.4),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.orange,
                              ),
                              onPressed:
                                  () => _addOrEditSalesman(existing: salesman),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed:
                                  () => _confirmDelete(
                                    _filteredSalesmen.indexOf(salesman),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditSalesman(),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
