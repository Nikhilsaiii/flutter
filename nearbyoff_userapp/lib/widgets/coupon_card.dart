import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CouponCard extends StatelessWidget {
  final String id;
  final String title;
  final String discount;
  final String expiryIso;
  final String description;
  final List<dynamic> images;
  final bool isFavorite;
  final bool isClaimed;
  final bool isUsed;
  final String? qrCode; // added for QR display
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onClaim;

  const CouponCard({
    super.key,
    required this.id,
    required this.title,
    required this.discount,
    required this.expiryIso,
    required this.description,
    required this.images,
    this.isFavorite = false,
    this.isClaimed = false,
    this.isUsed = false,
    this.qrCode,
    this.onFavoriteToggle,
    this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Coupon Image
                if (images.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      images.first,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.local_offer,
                        size: 40, color: Colors.grey),
                  ),

                const SizedBox(width: 12),

                // Coupon Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.isNotEmpty ? title : "Untitled Coupon",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description.isNotEmpty
                            ? description
                            : "No description available",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Discount: ${discount.isNotEmpty ? discount : "N/A"}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Expiry: ${expiryIso.isNotEmpty ? expiryIso : "No expiry"}",
                        style:
                            const TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Status / Buttons
            if (isClaimed && !isUsed && qrCode != null) ...[
              const Text(
                "Status: Active",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
              ),
              const SizedBox(height: 8),
              Center(
                child: QrImageView(
                  data: qrCode!,
                  version: QrVersions.auto,
                  size: 150.0,
                ),
              ),
            ] else if (isClaimed && isUsed) ...[
              const Text(
                "Status: Used",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 4),
              const Text(
                "This coupon is no longer valid",
                style: TextStyle(color: Colors.red),
              ),
            ] else if (!isClaimed && onClaim != null) ...[
              ElevatedButton(
                onPressed: onClaim,
                child: const Text("Claim"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
