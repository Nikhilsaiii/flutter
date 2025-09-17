import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nearby Stores Map")),
      body: const GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(17.3850, 78.4867), // Hyderabad coords example
          zoom: 12,
        ),
      ),
    );
  }
}
