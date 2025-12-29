import 'package:flutter/material.dart';

class ThemeSwitcherScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;

  const ThemeSwitcherScreen({super.key, required this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Switcher Demo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isDarkMode ? Icons.dark_mode : Icons.light_mode,
              size: 80,
              color: isDarkMode ? Colors.amber : Colors.blue,
            ),
            const SizedBox(height: 20),
            Text(
              isDarkMode ? 'Dark Mode' : 'Light Mode',
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: onToggleTheme,
              icon: const Icon(Icons.brightness_6),
              label: const Text('Toggle Theme'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
