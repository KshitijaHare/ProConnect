import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _savedUsername;
  String? _savedPassword;
  String? _savedRole;

  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _locationAccess = false;

  get SharedPreferences => null;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedUsername = prefs.getString('username') ?? 'N/A';
      _savedPassword = prefs.getString('password') ?? 'N/A';
      _savedRole = prefs.getString('role') ?? 'N/A';
    });
  }

  void _toggleDarkMode(bool value) {
    setState(() => _darkMode = value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dark mode ${_darkMode ? "enabled" : "disabled"}'),
      ),
    );
  }

  void _toggleNotifications(bool value) {
    setState(() => _notificationsEnabled = value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Notifications ${_notificationsEnabled ? "enabled" : "disabled"}',
        ),
      ),
    );
  }

  void _toggleLocationAccess(bool value) {
    setState(() => _locationAccess = value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Location access ${_locationAccess ? "enabled" : "disabled"}',
        ),
      ),
    );
  }

  void _clearCache() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Cache cleared')));
  }

  void _aboutApp() {
    showAboutDialog(
      context: context,
      applicationName: 'Salesman App',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2025 Your Company',
      children: const [
        Text('This app helps manage sales, products, and orders.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF00838F).withOpacity(0.1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text('Username: $_savedUsername'),
            subtitle: Text('Role: $_savedRole'),
          ),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: _darkMode,
            onChanged: _toggleDarkMode,
            secondary: const Icon(Icons.dark_mode),
          ),
          SwitchListTile(
            title: const Text('Enable Notifications'),
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
            secondary: const Icon(Icons.notifications),
          ),
          SwitchListTile(
            title: const Text('Allow Location Access'),
            value: _locationAccess,
            onChanged: _toggleLocationAccess,
            secondary: const Icon(Icons.location_on),
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services),
            title: const Text('Clear Cache'),
            onTap: _clearCache,
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: _aboutApp,
          ),
        ],
      ),
    );
  }
}
