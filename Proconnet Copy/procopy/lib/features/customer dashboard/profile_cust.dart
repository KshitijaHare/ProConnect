import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:procopy/features/customer%20dashboard/about_us.dart';
import 'package:procopy/features/customer%20dashboard/order_page_c.dart';
import 'package:procopy/features/customer%20dashboard/wishlist.dart';

class ProfileCustmPage extends StatefulWidget {
  final String userEmail; // Pass email from login screen

  const ProfileCustmPage({super.key, required this.userEmail});

  @override
  State<ProfileCustmPage> createState() => _ProfileCustmPageState();
}

class _ProfileCustmPageState extends State<ProfileCustmPage> {
  String userName = "Loading...";
  String userEmail = "";
  String userPhone = "";
  String userAddress = "";
  String documentId = ""; // Store document ID for updates
  bool isLoading = true;
  final String userImage =
      "https://cdn-icons-png.flaticon.com/512/3135/3135715.png";

  @override
  void initState() {
    super.initState();
    fetchCustomerData();
  }

  // Fetch customer data from Firestore
  Future<void> fetchCustomerData() async {
    try {
      String loggedInEmail = widget.userEmail;

      log("✅ Fetching data for email: $loggedInEmail");

      // Query Firestore for the customer with this email
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection("CustomerSignin")
              .where("Email", isEqualTo: loggedInEmail)
              .limit(1)
              .get();

      log("Query completed. Documents found: ${querySnapshot.docs.length}");

      if (querySnapshot.docs.isNotEmpty) {
        // Get the first matching document
        var customerDoc = querySnapshot.docs.first;
        Map<String, dynamic> data = customerDoc.data() as Map<String, dynamic>;

        log("✅ Customer Data Retrieved: $data");

        setState(() {
          documentId = customerDoc.id; // Store document ID
          userName = data['name'] ?? "User";
          userEmail = data['Email'] ?? loggedInEmail;
          userPhone = data['Phone Number'] ?? "N/A";
          userAddress = data['Address'] ?? "No address provided";
          isLoading = false;
        });
      } else {
        log("❌ No customer document found with email: $loggedInEmail");

        setState(() {
          userName = "User Not Found";
          userEmail = loggedInEmail;
          isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("No profile found for: $loggedInEmail"),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      log("❌ Error fetching customer data: $e");
      setState(() {
        userName = "Error loading data";
        userEmail = "Error occurred";
        isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  // Show Edit Profile Dialog
  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: userName);
    final phoneController = TextEditingController(text: userPhone);
    final addressController = TextEditingController(text: userAddress);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F7FA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.edit, color: Color(0xFF00838F)),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Edit Profile',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Name',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF00838F),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF00838F),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        color: Color(0xFF00838F),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF00838F),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: addressController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Address',
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        color: Color(0xFF00838F),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF00838F),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                onPressed: () {
                  _updateProfile(
                    nameController.text.trim(),
                    phoneController.text.trim(),
                    addressController.text.trim(),
                  );
                  Navigator.pop(context);
                },
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  // Update profile in Firestore
  Future<void> _updateProfile(
    String newName,
    String newPhone,
    String newAddress,
  ) async {
    if (documentId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Cannot update: Document ID not found"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Update Firestore document
      await FirebaseFirestore.instance
          .collection("CustomerSignin")
          .doc(documentId)
          .update({
            'name': newName,
            'Phone Number': newPhone,
            'Address': newAddress,
          });

      log("✅ Profile updated successfully");

      // Update local state
      setState(() {
        userName = newName;
        userPhone = newPhone;
        userAddress = newAddress;
      });

      // Close loading dialog
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      log("❌ Error updating profile: $e");

      // Close loading dialog
      Navigator.pop(context);

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error updating profile: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("My Profile", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00838F), Color(0xFF00ACC1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00838F)),
              )
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // 🧑‍💼 Profile Info Section
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00838F).withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 46,
                              backgroundImage: NetworkImage(userImage),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            userName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF263238),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.email_outlined,
                                size: 16,
                                color: Color(0xFF00838F),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  userEmail,
                                  style: const TextStyle(
                                    color: Color(0xFF546E7A),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.phone_outlined,
                                size: 16,
                                color: Color(0xFF00838F),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                userPhone,
                                style: const TextStyle(
                                  color: Color(0xFF546E7A),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: Color(0xFF00838F),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  userAddress,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF546E7A),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00838F),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            onPressed: _showEditProfileDialog,
                            icon: const Icon(
                              Icons.edit,
                              size: 18,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Edit Profile",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ⚙ Account Settings Section
                    _buildSectionTitle("Account Settings"),
                    _buildOption(Icons.shopping_bag_outlined, "My Orders", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OrdersCustPage(),
                        ),
                      );
                    }),
                    _buildOption(Icons.favorite_border, "My Wishlist", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WishlistCustmPage(),
                        ),
                      );
                    }),
                    _buildOption(
                      Icons.location_on_outlined,
                      "Saved Addresses",
                      () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Manage addresses coming soon..."),
                          ),
                        );
                      },
                    ),
                    _buildOption(Icons.payment_outlined, "Payment Methods", () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Payment options coming soon..."),
                        ),
                      );
                    }),

                    const SizedBox(height: 25),

                    // 📞 Support Section
                    _buildSectionTitle("Support"),
                    _buildOption(Icons.help_outline, "Help Center", () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Opening Help Center...")),
                      );
                    }),
                    _buildOption(Icons.info_outline, "About Us", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProConnectAboutUsPage(),
                        ),
                      );
                      // showAboutDialog(
                      //   context: context,
                      //   applicationName: "ProConnect",
                      //   applicationVersion: "1.0.0",
                      //   applicationLegalese: "© 2025 ProConnect Team",
                      // );
                    }),

                    const SizedBox(height: 25),

                    // 🚪 Logout Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00838F), Color(0xFF00ACC1)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00838F).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SizedBox(height: 10),
                      // child: ElevatedButton.icon(
                      //   style: ElevatedButton.styleFrom(
                      //     backgroundColor: Colors.transparent,
                      //     shadowColor: Colors.transparent,
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(12),
                      //     ),
                      //     minimumSize: const Size(double.infinity, 50),
                      //   ),
                      //   icon: const Icon(Icons.logout, color: Colors.white),
                      //   label: const Text(
                      //     "Logout",
                      //     style: TextStyle(
                      //       color: Colors.white,
                      //       fontWeight: FontWeight.bold,
                      //       fontSize: 16,
                      //     ),
                      //   ),
                      //   onPressed: () {
                      //     ScaffoldMessenger.of(context).showSnackBar(
                      //       const SnackBar(content: Text("Logging out...")),
                      //     );

                      //     // Navigate to login page
                      //     // Navigator.pushAndRemoveUntil(
                      //     //   context,
                      //     //   MaterialPageRoute(builder: (_) => LoginPage()),
                      //     //   (route) => false,
                      //     // );
                      //   },
                      // ),
                    ),
                  ],
                ),
              ),
    );
  }

  // 🔹 Section Title Widget
  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00838F), Color(0xFF00ACC1)],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Option Row Widget
  Widget _buildOption(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F7FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF00838F), size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Color(0xFF263238),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Color(0xFF00838F),
        ),
        onTap: onTap,
      ),
    );
  }
}
