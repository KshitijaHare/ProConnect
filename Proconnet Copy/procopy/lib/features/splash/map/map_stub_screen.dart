import 'package:flutter/material.dart';

class MapStubScreen extends StatelessWidget {
  const MapStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map, size: 88, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            const Text('Map integration placeholder'),
            const SizedBox(height: 8),
            const Text('Integrate google_maps_flutter & geolocator here'),
          ],
        ),
      ),
    );
  }
}
