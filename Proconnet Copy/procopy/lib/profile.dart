import 'package:flutter/material.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        backgroundColor: Colors.green,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Profile Header
          Row(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?img=3'), // dummy profile image
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'John Doe',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('john.doe@example.com'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Personal Info
          ListTile(
            leading: const Icon(Icons.person, color: Colors.green),
            title: const Text('Personal Info'),
            subtitle: const Text('Update name, email, phone'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navigate to Personal Info page
              Navigator.pushNamed(context, '/personalInfo');
            },
          ),
          const Divider(),

          // Payment Methods
          ListTile(
            leading: const Icon(Icons.payment, color: Colors.green),
            title: const Text('Payment Methods'),
            subtitle: const Text('Add or remove payment options'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navigate to Payment Methods page
              Navigator.pushNamed(context, '/paymentMethods');
            },
          ),
          const Divider(),

          // Addresses
          ListTile(
            leading: const Icon(Icons.location_on, color: Colors.green),
            title: const Text('Addresses'),
            subtitle: const Text('Manage shipping addresses'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navigate to Address Management page
              Navigator.pushNamed(context, '/addresses');
            },
          ),
          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              // Perform logout operation
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirm Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                        // Add logout logic here if using authentication
                      },
                      child: const Text('Logout', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
