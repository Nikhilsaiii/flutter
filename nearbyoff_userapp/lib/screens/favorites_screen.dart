import 'package:flutter/material.dart';
import 'package:nearbyoff_userapp/services/coupon_service.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = CouponService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        leading: BackButton(onPressed: () => Navigator.pop(context)), // ✅ back button
      ),
      body: StreamBuilder(
        stream: svc.streamFavorites(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Failed to load'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = (snap.data as dynamic).docs as List;
          if (docs.isEmpty) {
            return const Center(child: Text('No favorites yet'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i];
              final data = d.data();
              return ListTile(
                leading: const Icon(Icons.star, color: Colors.amber),
                title: Text(data['title'] ?? 'Coupon'),
                subtitle: Text(
                  'Discount: ${data['discount']} · Expiry: ${data['expiry']}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}
