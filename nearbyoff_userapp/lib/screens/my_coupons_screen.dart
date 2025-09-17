import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/coupon_service.dart';

class MyCouponsScreen extends StatelessWidget {
  final CouponService svc = CouponService();

  MyCouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Coupons")),
      body: StreamBuilder<QuerySnapshot>(
        stream: svc.streamMyCoupons(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final claims = snapshot.data!.docs;

          if (claims.isEmpty) return const Center(child: Text("No claimed coupons"));

          return ListView.builder(
            itemCount: claims.length,
            itemBuilder: (context, index) {
              final claim = claims[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(claim['title'] ?? "No title",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text("Discount: ${claim['discount']}"),
                      Text("Expiry: ${claim['expiryIso']}"),
                      Text("Status: ${claim['status']}", style: TextStyle(
                        color: claim['status'] == 'valid' ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      )),
                      const SizedBox(height: 12),
                      if (claim['status'] == 'valid')
                        Center(
                          child: QrImageView(
                            data: claim['claimId'], // unique QR for verification
                            version: QrVersions.auto,
                            size: 150.0,
                          ),
                        )
                      else
                        const Text("This coupon is no longer valid",
                            style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
