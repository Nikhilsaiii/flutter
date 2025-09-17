import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CouponQRCodeScreen extends StatelessWidget {
  final String qrData;

  const CouponQRCodeScreen({super.key, required this.qrData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your Coupon QR")),
      body: Center(
        child: QrImageView(
          data: qrData,
          version: QrVersions.auto,
          size: 250.0,
        ),
      ),
    );
  }
}

