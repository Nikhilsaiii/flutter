import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TestMapScreen extends StatefulWidget {
  const TestMapScreen({super.key});

  @override
  State<TestMapScreen> createState() => _TestMapScreenState();
}

class _TestMapScreenState extends State<TestMapScreen> {
  late GoogleMapController mapController;

  // Example: Hyderabad
  final LatLng _center = const LatLng(17.3850, 78.4867);

  final Set<Marker> _markers = {
    Marker(
      markerId: MarkerId('1'),
      position: LatLng(17.3850, 78.4867),
      infoWindow: InfoWindow(title: 'My Location', snippet: 'Hyderabad'),
    ),
    Marker(
      markerId: MarkerId('2'),
      position: LatLng(17.3875, 78.4917),
      infoWindow: InfoWindow(title: 'Starbucks', snippet: '10% Off Coupon'),
    ),
  };

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Test Google Map")),
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: CameraPosition(
          target: _center,
          zoom: 14.0,
        ),
        markers: _markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
    );
  }
}
