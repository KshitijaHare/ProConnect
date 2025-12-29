import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

// 🔑 Replace with your actual Google Maps API key
const String apiKey = 'AIzaSyCjzonDvaTxMUcivJ2vXqxo6W0g1LiODrg';

// ------------------------------
// AREA MODEL
// ------------------------------
class Area {
  final String name;
  final LatLng? center;
  final int radiusMeters;
  final bool useDeviceLocation;

  Area({
    required this.name,
    required this.center,
    required this.radiusMeters,
    required this.useDeviceLocation,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'center':
        center == null
            ? null
            : {'lat': center!.latitude, 'lng': center!.longitude},
    'radiusMeters': radiusMeters,
    'useDeviceLocation': useDeviceLocation,
  };
}

// ------------------------------
// FIRESTORE DATA FETCH PAGE
// ------------------------------
class FetchAreaPage extends StatefulWidget {
  const FetchAreaPage({super.key});

  @override
  State<FetchAreaPage> createState() => FetchAreaPageState();
}

class FetchAreaPageState extends State<FetchAreaPage> {
  final TextEditingController emailController = TextEditingController();
  String? userArea;
  bool loading = false;
  String? area;
  String? longitude;
  String? latitude;

  Future<void> fetchAreaField() async {
    setState(() => loading = true);

    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection("SalesmenSignin")
              .where("docid", isEqualTo: emailController.text.trim())
              .limit(1)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        final areaName = doc['area'] ?? 'Unknown Area';
        log("✅ Found area for ${emailController.text}: $areaName");

        setState(() {
          userArea = areaName;
          loading = false;
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => SalesmanFinderScreen(
                  area: Area(
                    name: areaName,
                    useDeviceLocation: false,
                    center: const LatLng(18.5204, 73.8567),
                    radiusMeters: 20000,
                  ),
                ),
          ),
        );
      } else {
        log("⚠️ No document found for docid: ${emailController.text}");
        setState(() => loading = false);
      }
    } catch (e) {
      log("❌ Error fetching area: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Fetch Area by Email")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Enter Email or Doc ID",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchAreaField,
              child: const Text("Fetch Area"),
            ),
            const SizedBox(height: 24),
            if (loading) const CircularProgressIndicator(),
            if (userArea != null)
              Text("Area: $userArea", style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

// ------------------------------
// MAIN SALESMAN FINDER SCREEN
// ------------------------------
class SalesmanFinderScreen extends StatefulWidget {
  final Area area;
  const SalesmanFinderScreen({super.key, required this.area});

  @override
  State<SalesmanFinderScreen> createState() => _SalesmanFinderScreenState();
}

class _SalesmanFinderScreenState extends State<SalesmanFinderScreen> {
  GoogleMapController? mapController;
  LatLng? currentCenter;
  LatLng? currentDevicePosition;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  bool loading = true;
  double distanceInKm = 0.0;
  String selectedTypeFilter = 'all';

  final List<String> businessTypes = [
    'company',
    'agency',
    'wholesaler',
    'retailer',
  ];

  final Map<String, String> googlePlaceTypes = {
    'company': 'establishment',
    'agency': 'insurance_agency',
    'wholesaler': 'store',
    'retailer': 'shopping_mall',
  };

  @override
  void initState() {
    super.initState();
    _prepareArea();
  }

  Future<void> _prepareArea() async {
    if (widget.area.useDeviceLocation) {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return;
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.deniedForever) return;

        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        currentDevicePosition = LatLng(pos.latitude, pos.longitude);
        currentCenter = currentDevicePosition;
      } catch (e) {
        debugPrint('Error getting device location: $e');
      }
    } else {
      currentCenter = widget.area.center;
    }

    currentCenter ??= const LatLng(18.5204, 73.8567);

    markers.add(
      Marker(
        markerId: const MarkerId('area_center'),
        position: currentCenter!,
        infoWindow: InfoWindow(title: widget.area.name),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentCenter!, 13),
    );
    await _getBusinessesInArea();
  }

  Future<void> _getBusinessesInArea() async {
    setState(() => loading = true);
    if (currentCenter == null) {
      setState(() => loading = false);
      return;
    }

    Set<Marker> placeMarkers = {};
    for (final type in businessTypes) {
      if (selectedTypeFilter != 'all' && selectedTypeFilter != type) continue;

      final googleType = googlePlaceTypes[type] ?? 'establishment';
      final url =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
          "?location=${currentCenter!.latitude},${currentCenter!.longitude}"
          "&radius=${widget.area.radiusMeters}"
          "&type=$googleType"
          "&key=$apiKey";

      try {
        final resp = await http.get(Uri.parse(url));
        if (resp.statusCode != 200) continue;
        final data = jsonDecode(resp.body);
        if (data['results'] == null) continue;

        for (var place in data['results']) {
          final lat = place['geometry']['location']['lat'] as num;
          final lng = place['geometry']['location']['lng'] as num;
          final name = place['name'] ?? 'Unknown';
          final placeId = place['place_id'] ?? '$type-${lat}_${lng}';
          final hue = _hueForType(type);

          final marker = Marker(
            markerId: MarkerId(placeId),
            position: LatLng(lat.toDouble(), lng.toDouble()),
            infoWindow: InfoWindow(title: name, snippet: type),
            icon: BitmapDescriptor.defaultMarkerWithHue(hue),
            onTap: () => _drawRoute(LatLng(lat.toDouble(), lng.toDouble())),
          );
          placeMarkers.add(marker);
        }
      } catch (e) {
        debugPrint('Error fetching places for $type: $e');
      }
    }

    setState(() {
      markers.removeWhere((m) => m.markerId.value != 'area_center');
      markers.addAll(placeMarkers);
      loading = false;
    });
  }

  double _hueForType(String type) {
    switch (type) {
      case 'company':
        return BitmapDescriptor.hueCyan;
      case 'agency':
        return BitmapDescriptor.hueYellow;
      case 'wholesaler':
        return BitmapDescriptor.hueRed;
      case 'retailer':
        return BitmapDescriptor.hueGreen;
      default:
        return BitmapDescriptor.hueAzure;
    }
  }

  Future<void> _drawRoute(LatLng destination) async {
    LatLng origin = currentDevicePosition ?? currentCenter!;
    final directionsUrl =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&key=$apiKey";

    final resp = await http.get(Uri.parse(directionsUrl));
    if (resp.statusCode != 200) return;
    final data = jsonDecode(resp.body);
    if (data['routes'] == null || (data['routes'] as List).isEmpty) return;

    final route = data['routes'][0];
    final overview = route['overview_polyline']?['points'] ?? '';
    final points = _decodePolyline(overview);

    final legs = route['legs'][0];
    final distanceText = legs['distance']?['text'] ?? '0 km';
    final distanceValue =
        double.tryParse(distanceText.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

    setState(() {
      polylines.clear();
      polylines.add(
        Polyline(
          polylineId: const PolylineId('You'),
          points: points,
          width: 6,
          color: Colors.blue,
        ),
      );
      distanceInKm = distanceValue;
    });
  }

  List<LatLng> _decodePolyline(String encoded) {
    if (encoded.isEmpty) return [];
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;
      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return polyline;
  }

  @override
  Widget build(BuildContext context) {
    final startCamera = CameraPosition(
      target: currentCenter ?? const LatLng(18.5204, 73.8567),
      zoom: 13,
    );
    return Scaffold(
      appBar: AppBar(title: Text('You are in: ${widget.area.name}')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: startCamera,
            onMapCreated: (c) => mapController = c,
            markers: markers,
            polylines: polylines,
            myLocationEnabled: true,
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25), // 🌫️ more transparent
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(2, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  LegendItem(color: Colors.cyan, label: 'Company'),
                  LegendItem(color: Colors.yellow, label: 'Agency'),
                  LegendItem(color: Colors.red, label: 'Wholesaler'),
                  LegendItem(color: Colors.green, label: 'Retailer'),
                  LegendItem(color: Colors.blue, label: 'You'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          LegendItem(color: Colors.cyan, label: 'Company'),
          LegendItem(color: Colors.yellow, label: 'Agency'),
          LegendItem(color: Colors.red, label: 'Wholesaler'),
          LegendItem(color: Colors.green, label: 'Retailer'),
        ],
      ),
    );
  }
}

// -----------------------------------------
//  MAIN AGENCY SCREEN
// -----------------------------------------

class AgencyFinderScreen extends StatefulWidget {
  final Area area;
  const AgencyFinderScreen({super.key, required this.area});

  @override
  State<AgencyFinderScreen> createState() => _AgencyFinderScreenState();
}

class _AgencyFinderScreenState extends State<AgencyFinderScreen> {
  GoogleMapController? mapController;
  LatLng? currentCenter;
  LatLng? currentDevicePosition;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  bool loading = true;
  double distanceInKm = 0.0;
  String selectedTypeFilter = 'all';

  final List<String> businessTypes = ['company', 'wholesaler', 'retailer'];

  final Map<String, String> googlePlaceTypes = {
    'company': 'establishment',
    // 'agency': 'insurance_agency',
    'wholesaler': 'store',
    'retailer': 'shopping_mall',
  };

  @override
  void initState() {
    super.initState();
    _prepareArea();
  }

  Future<void> _prepareArea() async {
    if (widget.area.useDeviceLocation) {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return;
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.deniedForever) return;

        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        currentDevicePosition = LatLng(pos.latitude, pos.longitude);
        currentCenter = currentDevicePosition;
      } catch (e) {
        debugPrint('Error getting device location: $e');
      }
    } else {
      currentCenter = widget.area.center;
    }

    currentCenter ??= const LatLng(18.5204, 73.8567);

    markers.add(
      Marker(
        markerId: const MarkerId('area_center'),
        position: currentCenter!,
        infoWindow: InfoWindow(title: widget.area.name),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentCenter!, 13),
    );
    await _getBusinessesInArea();
  }

  Future<void> _getBusinessesInArea() async {
    setState(() => loading = true);
    if (currentCenter == null) {
      setState(() => loading = false);
      return;
    }

    Set<Marker> placeMarkers = {};
    for (final type in businessTypes) {
      if (selectedTypeFilter != 'all' && selectedTypeFilter != type) continue;

      final googleType = googlePlaceTypes[type] ?? 'establishment';
      final url =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
          "?location=${currentCenter!.latitude},${currentCenter!.longitude}"
          "&radius=${widget.area.radiusMeters}"
          "&type=$googleType"
          "&key=$apiKey";

      try {
        final resp = await http.get(Uri.parse(url));
        if (resp.statusCode != 200) continue;
        final data = jsonDecode(resp.body);
        if (data['results'] == null) continue;

        for (var place in data['results']) {
          final lat = place['geometry']['location']['lat'] as num;
          final lng = place['geometry']['location']['lng'] as num;
          final name = place['name'] ?? 'Unknown';
          final placeId = place['place_id'] ?? '$type-${lat}_${lng}';
          final hue = _hueForType(type);

          final marker = Marker(
            markerId: MarkerId(placeId),
            position: LatLng(lat.toDouble(), lng.toDouble()),
            infoWindow: InfoWindow(title: name, snippet: type),
            icon: BitmapDescriptor.defaultMarkerWithHue(hue),
            onTap: () => _drawRoute(LatLng(lat.toDouble(), lng.toDouble())),
          );
          placeMarkers.add(marker);
        }
      } catch (e) {
        debugPrint('Error fetching places for $type: $e');
      }
    }

    setState(() {
      markers.removeWhere((m) => m.markerId.value != 'area_center');
      markers.addAll(placeMarkers);
      loading = false;
    });
  }

  double _hueForType(String type) {
    switch (type) {
      case 'company':
        return BitmapDescriptor.hueCyan;
      // case 'agency':
      //   return BitmapDescriptor.hueYellow;
      case 'wholesaler':
        return BitmapDescriptor.hueRed;
      case 'retailer':
        return BitmapDescriptor.hueGreen;
      default:
        return BitmapDescriptor.hueAzure;
    }
  }

  Future<void> _drawRoute(LatLng destination) async {
    LatLng origin = currentDevicePosition ?? currentCenter!;
    final directionsUrl =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&key=$apiKey";

    final resp = await http.get(Uri.parse(directionsUrl));
    if (resp.statusCode != 200) return;
    final data = jsonDecode(resp.body);
    if (data['routes'] == null || (data['routes'] as List).isEmpty) return;

    final route = data['routes'][0];
    final overview = route['overview_polyline']?['points'] ?? '';
    final points = _decodePolyline(overview);

    final legs = route['legs'][0];
    final distanceText = legs['distance']?['text'] ?? '0 km';
    final distanceValue =
        double.tryParse(distanceText.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

    setState(() {
      polylines.clear();
      polylines.add(
        Polyline(
          polylineId: const PolylineId('You'),
          points: points,
          width: 6,
          color: Colors.blue,
        ),
      );
      distanceInKm = distanceValue;
    });
  }

  List<LatLng> _decodePolyline(String encoded) {
    if (encoded.isEmpty) return [];
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;
      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return polyline;
  }

  @override
  Widget build(BuildContext context) {
    final startCamera = CameraPosition(
      target: currentCenter ?? const LatLng(18.5204, 73.8567),
      zoom: 13,
    );
    return Scaffold(
      appBar: AppBar(title: Text('You are in: ${widget.area.name}')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: startCamera,
            onMapCreated: (c) => mapController = c,
            markers: markers,
            polylines: polylines,
            myLocationEnabled: true,
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25), // 🌫️ more transparent
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(2, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  LegendItem(color: Colors.cyan, label: 'Company'),
                  // LegendItem(color: Colors.yellow, label: 'Agency'),
                  LegendItem(color: Colors.red, label: 'Wholesaler'),
                  LegendItem(color: Colors.green, label: 'Retailer'),
                  LegendItem(color: Colors.blue, label: 'You'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          LegendItem(color: Colors.cyan, label: 'Company'),
          // LegendItem(color: Colors.yellow, label: 'Agency'),
          LegendItem(color: Colors.red, label: 'Wholesaler'),
          LegendItem(color: Colors.green, label: 'Retailer'),
        ],
      ),
    );
  }
}

// ------------------------------
//  MAIN COMPANY SCREEN
// ------------------------------

class CompanyFinderScreen extends StatefulWidget {
  final Area area;
  const CompanyFinderScreen({super.key, required this.area});

  @override
  State<CompanyFinderScreen> createState() => _CompanyFinderScreenState();
}

class _CompanyFinderScreenState extends State<CompanyFinderScreen> {
  GoogleMapController? mapController;
  LatLng? currentCenter;
  LatLng? currentDevicePosition;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  bool loading = true;
  double distanceInKm = 0.0;
  String selectedTypeFilter = 'all';

  final List<String> businessTypes = ['company', 'wholesaler', 'retailer'];

  final Map<String, String> googlePlaceTypes = {
    'company': 'establishment',
    'agency': 'insurance_agency',
    'wholesaler': 'store',
    'retailer': 'shopping_mall',
  };

  @override
  void initState() {
    super.initState();
    _prepareArea();
  }

  Future<void> _prepareArea() async {
    if (widget.area.useDeviceLocation) {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return;
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.deniedForever) return;

        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        currentDevicePosition = LatLng(pos.latitude, pos.longitude);
        currentCenter = currentDevicePosition;
      } catch (e) {
        debugPrint('Error getting device location: $e');
      }
    } else {
      currentCenter = widget.area.center;
    }

    currentCenter ??= const LatLng(18.5204, 73.8567);

    markers.add(
      Marker(
        markerId: const MarkerId('area_center'),
        position: currentCenter!,
        infoWindow: InfoWindow(title: widget.area.name),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentCenter!, 13),
    );
    await _getBusinessesInArea();
  }

  Future<void> _getBusinessesInArea() async {
    setState(() => loading = true);
    if (currentCenter == null) {
      setState(() => loading = false);
      return;
    }

    Set<Marker> placeMarkers = {};
    for (final type in businessTypes) {
      if (selectedTypeFilter != 'all' && selectedTypeFilter != type) continue;

      final googleType = googlePlaceTypes[type] ?? 'establishment';
      final url =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
          "?location=${currentCenter!.latitude},${currentCenter!.longitude}"
          "&radius=${widget.area.radiusMeters}"
          "&type=$googleType"
          "&key=$apiKey";

      try {
        final resp = await http.get(Uri.parse(url));
        if (resp.statusCode != 200) continue;
        final data = jsonDecode(resp.body);
        if (data['results'] == null) continue;

        for (var place in data['results']) {
          final lat = place['geometry']['location']['lat'] as num;
          final lng = place['geometry']['location']['lng'] as num;
          final name = place['name'] ?? 'Unknown';
          final placeId = place['place_id'] ?? '$type-${lat}_${lng}';
          final hue = _hueForType(type);

          final marker = Marker(
            markerId: MarkerId(placeId),
            position: LatLng(lat.toDouble(), lng.toDouble()),
            infoWindow: InfoWindow(title: name, snippet: type),
            icon: BitmapDescriptor.defaultMarkerWithHue(hue),
            onTap: () => _drawRoute(LatLng(lat.toDouble(), lng.toDouble())),
          );
          placeMarkers.add(marker);
        }
      } catch (e) {
        debugPrint('Error fetching places for $type: $e');
      }
    }

    setState(() {
      markers.removeWhere((m) => m.markerId.value != 'area_center');
      markers.addAll(placeMarkers);
      loading = false;
    });
  }

  double _hueForType(String type) {
    switch (type) {
      case 'company':
        return BitmapDescriptor.hueCyan;
      case 'agency':
        return BitmapDescriptor.hueYellow;
      case 'wholesaler':
        return BitmapDescriptor.hueRed;
      case 'retailer':
        return BitmapDescriptor.hueGreen;
      default:
        return BitmapDescriptor.hueAzure;
    }
  }

  Future<void> _drawRoute(LatLng destination) async {
    LatLng origin = currentDevicePosition ?? currentCenter!;
    final directionsUrl =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&key=$apiKey";

    final resp = await http.get(Uri.parse(directionsUrl));
    if (resp.statusCode != 200) return;
    final data = jsonDecode(resp.body);
    if (data['routes'] == null || (data['routes'] as List).isEmpty) return;

    final route = data['routes'][0];
    final overview = route['overview_polyline']?['points'] ?? '';
    final points = _decodePolyline(overview);

    final legs = route['legs'][0];
    final distanceText = legs['distance']?['text'] ?? '0 km';
    final distanceValue =
        double.tryParse(distanceText.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

    setState(() {
      polylines.clear();
      polylines.add(
        Polyline(
          polylineId: const PolylineId('You'),
          points: points,
          width: 6,
          color: Colors.blue,
        ),
      );
      distanceInKm = distanceValue;
    });
  }

  List<LatLng> _decodePolyline(String encoded) {
    if (encoded.isEmpty) return [];
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;
      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return polyline;
  }

  @override
  Widget build(BuildContext context) {
    final startCamera = CameraPosition(
      target: currentCenter ?? const LatLng(18.5204, 73.8567),
      zoom: 13,
    );
    return Scaffold(
      appBar: AppBar(title: Text('You are in: ${widget.area.name}')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: startCamera,
            onMapCreated: (c) => mapController = c,
            markers: markers,
            polylines: polylines,
            myLocationEnabled: true,
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25), // 🌫️ more transparent
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(2, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  LegendItem(color: Colors.cyan, label: 'Company'),
                  LegendItem(color: Colors.yellow, label: 'Agency'),
                  LegendItem(color: Colors.red, label: 'Wholesaler'),
                  LegendItem(color: Colors.green, label: 'Retailer'),
                  LegendItem(color: Colors.blue, label: 'You'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          LegendItem(color: Colors.cyan, label: 'Company'),
          LegendItem(color: Colors.yellow, label: 'Agency'),
          LegendItem(color: Colors.red, label: 'Wholesaler'),
          LegendItem(color: Colors.green, label: 'Retailer'),
        ],
      ),
    );
  }
}

// --------------------------
// MAIN SHOPKEEPER SCREEN
// ---------------------------

class ShopFinderScreen extends StatefulWidget {
  final Area area;
  const ShopFinderScreen({super.key, required this.area});

  @override
  State<ShopFinderScreen> createState() => _ShopFinderScreenState();
}

class _ShopFinderScreenState extends State<ShopFinderScreen> {
  GoogleMapController? mapController;
  LatLng? currentCenter;
  LatLng? currentDevicePosition;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  bool loading = true;
  double distanceInKm = 0.0;
  String selectedTypeFilter = 'all';

  final List<String> businessTypes = ['company', 'wholesaler', 'retailer'];

  final Map<String, String> googlePlaceTypes = {
    'company': 'establishment',
    'agency': 'insurance_agency',
    // 'wholesaler': 'store',
    // 'retailer': 'shopping_mall',
  };

  @override
  void initState() {
    super.initState();
    _prepareArea();
  }

  Future<void> _prepareArea() async {
    if (widget.area.useDeviceLocation) {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return;
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.deniedForever) return;

        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        currentDevicePosition = LatLng(pos.latitude, pos.longitude);
        currentCenter = currentDevicePosition;
      } catch (e) {
        debugPrint('Error getting device location: $e');
      }
    } else {
      currentCenter = widget.area.center;
    }

    currentCenter ??= const LatLng(18.5204, 73.8567);

    markers.add(
      Marker(
        markerId: const MarkerId('area_center'),
        position: currentCenter!,
        infoWindow: InfoWindow(title: widget.area.name),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentCenter!, 13),
    );
    await _getBusinessesInArea();
  }

  Future<void> _getBusinessesInArea() async {
    setState(() => loading = true);
    if (currentCenter == null) {
      setState(() => loading = false);
      return;
    }

    Set<Marker> placeMarkers = {};
    for (final type in businessTypes) {
      if (selectedTypeFilter != 'all' && selectedTypeFilter != type) continue;

      final googleType = googlePlaceTypes[type] ?? 'establishment';
      final url =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
          "?location=${currentCenter!.latitude},${currentCenter!.longitude}"
          "&radius=${widget.area.radiusMeters}"
          "&type=$googleType"
          "&key=$apiKey";

      try {
        final resp = await http.get(Uri.parse(url));
        if (resp.statusCode != 200) continue;
        final data = jsonDecode(resp.body);
        if (data['results'] == null) continue;

        for (var place in data['results']) {
          final lat = place['geometry']['location']['lat'] as num;
          final lng = place['geometry']['location']['lng'] as num;
          final name = place['name'] ?? 'Unknown';
          final placeId = place['place_id'] ?? '$type-${lat}_${lng}';
          final hue = _hueForType(type);

          final marker = Marker(
            markerId: MarkerId(placeId),
            position: LatLng(lat.toDouble(), lng.toDouble()),
            infoWindow: InfoWindow(title: name, snippet: type),
            icon: BitmapDescriptor.defaultMarkerWithHue(hue),
            onTap: () => _drawRoute(LatLng(lat.toDouble(), lng.toDouble())),
          );
          placeMarkers.add(marker);
        }
      } catch (e) {
        debugPrint('Error fetching places for $type: $e');
      }
    }

    setState(() {
      markers.removeWhere((m) => m.markerId.value != 'area_center');
      markers.addAll(placeMarkers);
      loading = false;
    });
  }

  double _hueForType(String type) {
    switch (type) {
      case 'company':
        return BitmapDescriptor.hueCyan;
      case 'agency':
        return BitmapDescriptor.hueYellow;
      // case 'wholesaler':
      // return BitmapDescriptor.hueRed;
      // case 'retailer':
      // return BitmapDescriptor.hueGreen;
      default:
        return BitmapDescriptor.hueAzure;
    }
  }

  Future<void> _drawRoute(LatLng destination) async {
    LatLng origin = currentDevicePosition ?? currentCenter!;
    final directionsUrl =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&key=$apiKey";

    final resp = await http.get(Uri.parse(directionsUrl));
    if (resp.statusCode != 200) return;
    final data = jsonDecode(resp.body);
    if (data['routes'] == null || (data['routes'] as List).isEmpty) return;

    final route = data['routes'][0];
    final overview = route['overview_polyline']?['points'] ?? '';
    final points = _decodePolyline(overview);

    final legs = route['legs'][0];
    final distanceText = legs['distance']?['text'] ?? '0 km';
    final distanceValue =
        double.tryParse(distanceText.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

    setState(() {
      polylines.clear();
      polylines.add(
        Polyline(
          polylineId: const PolylineId('You'),
          points: points,
          width: 6,
          color: Colors.blue,
        ),
      );
      distanceInKm = distanceValue;
    });
  }

  List<LatLng> _decodePolyline(String encoded) {
    if (encoded.isEmpty) return [];
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;
      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return polyline;
  }

  @override
  Widget build(BuildContext context) {
    final startCamera = CameraPosition(
      target: currentCenter ?? const LatLng(18.5204, 73.8567),
      zoom: 13,
    );
    return Scaffold(
      appBar: AppBar(title: Text('You are in: ${widget.area.name}')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: startCamera,
            onMapCreated: (c) => mapController = c,
            markers: markers,
            polylines: polylines,
            myLocationEnabled: true,
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25), // 🌫️ more transparent
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(2, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  LegendItem(color: Colors.cyan, label: 'Company'),
                  LegendItem(color: Colors.yellow, label: 'Agency'),
                  // LegendItem(color: Colors.red, label: 'Wholesaler'),
                  // LegendItem(color: Colors.green, label: 'Retailer'),
                  LegendItem(color: Colors.blue, label: 'You'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          LegendItem(color: Colors.cyan, label: 'Company'),
          LegendItem(color: Colors.yellow, label: 'Agency'),
          // LegendItem(color: Colors.red, label: 'Wholesaler'),
          // LegendItem(color: Colors.green, label: 'Retailer'),
        ],
      ),
    );
  }
}

// ------------------------------
// MAIN CUSTOMER SCREEN
// ------------------------------
class CustomerFinderScreen extends StatefulWidget {
  final Area area;
  const CustomerFinderScreen({super.key, required this.area});

  @override
  State<CustomerFinderScreen> createState() => _CustomerFinderScreenState();
}

class _CustomerFinderScreenState extends State<CustomerFinderScreen> {
  GoogleMapController? mapController;
  LatLng? currentCenter;
  LatLng? currentDevicePosition;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  bool loading = true;
  double distanceInKm = 0.0;
  String selectedTypeFilter = 'all';

  final List<String> businessTypes = [
    'company',
    'agency',
    'wholesaler',
    'retailer',
  ];

  final Map<String, String> googlePlaceTypes = {
    'company': 'establishment',
    'agency': 'insurance_agency',
    'wholesaler': 'store',
    'retailer': 'shopping_mall',
  };

  @override
  void initState() {
    super.initState();
    _prepareArea();
  }

  Future<void> _prepareArea() async {
    if (widget.area.useDeviceLocation) {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return;
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.deniedForever) return;

        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        currentDevicePosition = LatLng(pos.latitude, pos.longitude);
        currentCenter = currentDevicePosition;
      } catch (e) {
        debugPrint('Error getting device location: $e');
      }
    } else {
      currentCenter = widget.area.center;
    }

    currentCenter ??= const LatLng(18.5204, 73.8567);

    markers.add(
      Marker(
        markerId: const MarkerId('area_center'),
        position: currentCenter!,
        infoWindow: InfoWindow(title: widget.area.name),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentCenter!, 13),
    );
    await _getBusinessesInArea();
  }

  Future<void> _getBusinessesInArea() async {
    setState(() => loading = true);
    if (currentCenter == null) {
      setState(() => loading = false);
      return;
    }

    Set<Marker> placeMarkers = {};
    for (final type in businessTypes) {
      if (selectedTypeFilter != 'all' && selectedTypeFilter != type) continue;

      final googleType = googlePlaceTypes[type] ?? 'establishment';
      final url =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
          "?location=${currentCenter!.latitude},${currentCenter!.longitude}"
          "&radius=${widget.area.radiusMeters}"
          "&type=$googleType"
          "&key=$apiKey";

      try {
        final resp = await http.get(Uri.parse(url));
        if (resp.statusCode != 200) continue;
        final data = jsonDecode(resp.body);
        if (data['results'] == null) continue;

        for (var place in data['results']) {
          final lat = place['geometry']['location']['lat'] as num;
          final lng = place['geometry']['location']['lng'] as num;
          final name = place['name'] ?? 'Unknown';
          final placeId = place['place_id'] ?? '$type-${lat}_${lng}';
          final hue = _hueForType(type);

          final marker = Marker(
            markerId: MarkerId(placeId),
            position: LatLng(lat.toDouble(), lng.toDouble()),
            infoWindow: InfoWindow(title: name, snippet: type),
            icon: BitmapDescriptor.defaultMarkerWithHue(hue),
            onTap: () => _drawRoute(LatLng(lat.toDouble(), lng.toDouble())),
          );
          placeMarkers.add(marker);
        }
      } catch (e) {
        debugPrint('Error fetching places for $type: $e');
      }
    }

    setState(() {
      markers.removeWhere((m) => m.markerId.value != 'area_center');
      markers.addAll(placeMarkers);
      loading = false;
    });
  }

  double _hueForType(String type) {
    switch (type) {
      case 'company':
        return BitmapDescriptor.hueCyan;
      case 'agency':
        return BitmapDescriptor.hueYellow;
      case 'wholesaler':
        return BitmapDescriptor.hueRed;
      case 'retailer':
        return BitmapDescriptor.hueGreen;
      default:
        return BitmapDescriptor.hueAzure;
    }
  }

  Future<void> _drawRoute(LatLng destination) async {
    LatLng origin = currentDevicePosition ?? currentCenter!;
    final directionsUrl =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&key=$apiKey";

    final resp = await http.get(Uri.parse(directionsUrl));
    if (resp.statusCode != 200) return;
    final data = jsonDecode(resp.body);
    if (data['routes'] == null || (data['routes'] as List).isEmpty) return;

    final route = data['routes'][0];
    final overview = route['overview_polyline']?['points'] ?? '';
    final points = _decodePolyline(overview);

    final legs = route['legs'][0];
    final distanceText = legs['distance']?['text'] ?? '0 km';
    final distanceValue =
        double.tryParse(distanceText.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

    setState(() {
      polylines.clear();
      polylines.add(
        Polyline(
          polylineId: const PolylineId('You'),
          points: points,
          width: 6,
          color: Colors.blue,
        ),
      );
      distanceInKm = distanceValue;
    });
  }

  List<LatLng> _decodePolyline(String encoded) {
    if (encoded.isEmpty) return [];
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;
      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return polyline;
  }

  @override
  Widget build(BuildContext context) {
    final startCamera = CameraPosition(
      target: currentCenter ?? const LatLng(18.5204, 73.8567),
      zoom: 13,
    );
    return Scaffold(
      appBar: AppBar(title: Text('You are in: ${widget.area.name}')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: startCamera,
            onMapCreated: (c) => mapController = c,
            markers: markers,
            polylines: polylines,
            myLocationEnabled: true,
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25), // 🌫️ more transparent
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(2, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  LegendItem(color: Colors.cyan, label: 'Company'),
                  LegendItem(color: Colors.yellow, label: 'Agency'),
                  LegendItem(color: Colors.red, label: 'Wholesaler'),
                  LegendItem(color: Colors.green, label: 'Retailer'),
                  LegendItem(color: Colors.blue, label: 'You'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          LegendItem(color: Colors.cyan, label: 'Company'),
          LegendItem(color: Colors.yellow, label: 'Agency'),
          LegendItem(color: Colors.red, label: 'Wholesaler'),
          LegendItem(color: Colors.green, label: 'Retailer'),
        ],
      ),
    );
  }
}

// --------------------------
// DEFAULT MAP SCREEN (User Location Only)
// ---------------------------

class DefaultMapScreen extends StatefulWidget {
  final Area area;
  const DefaultMapScreen({super.key, required this.area});

  @override
  State<DefaultMapScreen> createState() => _DefaultMapScreenState();
}

class _DefaultMapScreenState extends State<DefaultMapScreen> {
  GoogleMapController? mapController;
  LatLng? currentCenter;
  LatLng? currentDevicePosition;
  Set<Marker> markers = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _prepareArea();
  }

  Future<void> _prepareArea() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return;

      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      currentDevicePosition = LatLng(pos.latitude, pos.longitude);
      currentCenter = currentDevicePosition;

      markers.add(
        Marker(
          markerId: const MarkerId('you'),
          position: currentCenter!,
          infoWindow: const InfoWindow(title: 'You are here'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );

      setState(() => loading = false);

      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(currentCenter!, 15),
      );
    } catch (e) {
      debugPrint('Error getting device location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final startCamera = CameraPosition(
      target: currentCenter ?? const LatLng(18.5204, 73.8567),
      zoom: 15,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Your Location')),
      body: GoogleMap(
        initialCameraPosition: startCamera,
        onMapCreated: (c) => mapController = c,
        markers: markers,
        myLocationEnabled: true,
        zoomControlsEnabled: true,
      ),
    );
  }
}

class LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const LegendItem({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.6),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  blurRadius: 2,
                  offset: Offset(0.5, 0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------
// MAIN ENTRY POINT
// ------------------------------
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Salesman Finder',
//       home: FetchAreaPage(),
//     );
//   }
// }
