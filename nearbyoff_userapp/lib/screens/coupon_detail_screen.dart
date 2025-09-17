import 'package:flutter/material.dart';
import '../services/coupon_service.dart';

class CouponDetailScreen extends StatefulWidget {
  final Map<String, dynamic> coupon;
  final CouponService svc;

  const CouponDetailScreen({
    super.key,
    required this.coupon,
    required this.svc,
  });

  @override
  State<CouponDetailScreen> createState() => _CouponDetailScreenState();
}

class _CouponDetailScreenState extends State<CouponDetailScreen> {
  bool isFavorite = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    final fav = await widget.svc.isFavorite(widget.coupon['id']);
    setState(() {
      isFavorite = fav;
      isLoading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    setState(() => isLoading = true);
    await widget.svc.toggleFavorite(widget.coupon['id'], widget.coupon, !isFavorite);
    setState(() {
      isFavorite = !isFavorite;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final coupon = widget.coupon;

    return Scaffold(
      appBar: AppBar(
        title: Text(coupon['title'] ?? "Coupon Details"),
        actions: [
          IconButton(
            icon: isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
            onPressed: isLoading ? null : _toggleFavorite,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              coupon['title'] ?? "",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if ((coupon['images'] ?? []).isNotEmpty)
              Image.network(
                coupon['images'][0],
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            const SizedBox(height: 12),
            Text(
              coupon['description'] ?? "",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              "Discount: ${coupon['discount'] ?? ""}",
              style: const TextStyle(
                fontSize: 16,
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Expiry: ${coupon['expiryIso'] ?? ""}",
              style: const TextStyle(fontSize: 14, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
