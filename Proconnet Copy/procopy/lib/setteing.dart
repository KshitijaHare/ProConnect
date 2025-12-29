import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:procopy/features/splash/supplay_chain.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:procopy/features/agency%20dashboard/profileapage.dart';

// Assuming SupplyChainLoginPage and ProfilePage exist/are imported correctly

class SettingsPage extends StatefulWidget {
  // This callback is used to communicate the theme change up to the root widget
  final ValueChanged<ThemeMode>? onThemeChanged;

  const SettingsPage({super.key, this.onThemeChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // User info
  String userName = "User";

  // Preferences
  bool notificationsEnabled = true;
  bool darkModeEnabled = false;
  String selectedLanguage = "English";

  final List<String> languages = [
    "English",
    "Spanish",
    "French",
    "German",
    "Hindi",
    "Chinese",
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? "User";
      // userEmail = prefs.getString('userEmail') ?? "example@email.com";
      // userRole = prefs.getString('userRole') ?? "Customer";
      notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
      darkModeEnabled = prefs.getBool('darkModeEnabled') ?? false;
      selectedLanguage = prefs.getString('selectedLanguage') ?? "English";
    });
    // Set initial theme based on loaded setting to avoid flickering on first open
    if (widget.onThemeChanged != null) {
      widget.onThemeChanged!(
        darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
      );
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', notificationsEnabled);
    await prefs.setBool('darkModeEnabled', darkModeEnabled);
    await prefs.setString('selectedLanguage', selectedLanguage);
  }

  Future<void> _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', userName);
    // await prefs.setString('userEmail', userEmail);
    // await prefs.setString('userRole', userRole);
  }

  ThemeMode themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      themeMode =
          themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _showChangePasswordDialog() {
    final oldPass = TextEditingController();
    final newPass = TextEditingController();

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Change Password"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: oldPass,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Old Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: newPass,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "New Password",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Password changed successfully"),
                    ),
                  );
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Delete Account"),
            content: const Text(
              "Are you sure you want to delete your account? This action cannot be undone.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear();

                  if (mounted) {
                    // NOTE: Proper navigation back to login from a deep context
                    // requires the main app to provide a way to access the login page.
                    // Assuming SupplyChainLoginPage is accessible from here for logout.
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        // You must update this if your log_in page is not a const constructor
                        builder: (_) => ProLoginPage(),
                      ),
                      (route) => false,
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Account deleted successfully"),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                },
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  void _showInfoSheet(BuildContext context, String title, String message) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(message, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00838F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Close",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _showContactSupportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Contact Support",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  "You can call or email our support team for assistance.",
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        final Uri phoneUri = Uri(
                          scheme: 'tel',
                          path: '+918080251316',
                        ); // Replace with your number
                        // if (await canLaunchUrl(phoneUri)) {
                        //   await launchUrl(phoneUri);
                        // }
                      },
                      icon: const Icon(Icons.call, color: Colors.white),
                      label: const Text("Call"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final Uri emailUri = Uri(
                          scheme: 'mailto',
                          path: 'support@example.com',
                          query: 'subject=App Support',
                        );
                        // if (await canLaunchUrl(emailUri)) {
                        //   await launchUrl(emailUri);
                        // }
                      },
                      icon: const Icon(Icons.email, color: Colors.white),
                      label: const Text("Email"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00838F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Close"),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    Color iconColor = const Color(0xFF00838F),
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  Widget buildSettingsCard(List<Widget> children) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings"), elevation: 0.5),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Account Section
            _buildSectionTitle("Account"),
            buildSettingsCard([
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: const Color(0xFF00838F),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                  userName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                // subtitle: Text("$userEmail | $userRole"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AgencyProfilePage(),
                      ),
                    ),
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.lock_outline,
                title: "Change Password",
                subtitle: "Update your current password",
                onTap: _showChangePasswordDialog,
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.delete_outline,
                iconColor: Colors.red,
                title: "Delete Account",
                subtitle: "Permanently delete your account",
                onTap: () => _showDeleteAccountDialog(context),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.red,
                ),
              ),
            ]),

            // Preferences Section
            _buildSectionTitle("Preferences"),
            buildSettingsCard([
              // Notifications
              ListTile(
                leading: Icon(
                  notificationsEnabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  color: const Color(0xFF00838F),
                ),
                title: const Text("Notifications"),
                trailing: Switch(
                  value: notificationsEnabled,
                  onChanged: (bool value) {
                    setState(() => notificationsEnabled = value);
                    _saveSettings();
                  },
                  activeColor: const Color(0xFF00838F),
                ),
              ),
              const Divider(height: 1),

              // Appearance (Dark Mode) - MODIFIED LOGIC
              ListTile(
                leading: Icon(
                  darkModeEnabled
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color:
                      darkModeEnabled ? Colors.amber : const Color(0xFF00838F),
                ),
                title: GestureDetector(
                  onTap: () {
                    toggleTheme();
                    log("theme changed");
                  },
                  child: const Text("Dark Mode"),
                ),
                trailing: Switch(
                  value: darkModeEnabled,
                  onChanged: (bool value) async {
                    setState(() {
                      darkModeEnabled = value;
                    });

                    // 1. Save the new preference
                    await _saveSettings();

                    // 2. CRITICAL: Call the callback to update the ThemeMode in the MainApp
                    if (widget.onThemeChanged != null) {
                      widget.onThemeChanged!(
                        value ? ThemeMode.dark : ThemeMode.light,
                      );
                    }
                  },
                  activeColor: const Color(0xFF00838F),
                ),
              ),
              const Divider(height: 1),

              // Language
              ListTile(
                leading: const Icon(
                  Icons.language_outlined,
                  color: const Color(0xFF00838F),
                ),
                title: const Text("Language"),
                trailing: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedLanguage,
                    items:
                        languages
                            .map(
                              (lang) => DropdownMenuItem(
                                value: lang,
                                child: Text(lang),
                              ),
                            )
                            .toList(),
                    onChanged: (value) async {
                      if (value != null) {
                        setState(() => selectedLanguage = value);
                        await _saveSettings();
                      }
                    },
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 25),

            // About Section
            _buildSectionTitle("About"),
            buildSettingsCard([
              const ListTile(
                leading: Icon(Icons.info_outline, color: Colors.cyan),
                title: Text("App Version"),
                subtitle: Text("v1.0.0"),
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.support_agent,
                title: "Contact Support",
                subtitle: "Get help or report a technical issue",
                onTap: () => _showContactSupportSheet(context),
              ),
              const Divider(height: 1),
              _buildListTile(
                icon: Icons.privacy_tip_outlined,
                title: "Privacy Policy",
                subtitle: "Read our terms and privacy policy",
                onTap:
                    () => _showInfoSheet(
                      context,
                      "Privacy Policy",
                      "We respect your privacy. No personal data is shared with third parties.",
                    ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
