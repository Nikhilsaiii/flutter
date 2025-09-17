import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class CouponService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Toggle favorite status of a coupon
  Future<void> toggleFavorite(
      String couponId, Map<String, dynamic> coupon, bool add) async {
    final userId = _auth.currentUser!.uid;
    final favRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(couponId);

    if (add) {
      await favRef.set({
        'title': coupon['title'] ?? '',
        'discount': coupon['discount'] ?? '',
        'expiryIso': coupon['expiryIso'] ?? '',
        'description': coupon['description'] ?? '',
        'images': coupon['images'] ?? [],
        'category': coupon['category'] ?? '',
        'addedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await favRef.delete();
    }
  }

  /// Check if a coupon is favorite
  Future<bool> isFavorite(String couponId) async {
    final userId = _auth.currentUser!.uid;
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(couponId)
        .get();
    return doc.exists;
  }

  /// Stream all favorite coupons
  Stream<QuerySnapshot> streamFavorites() {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots();
  }

  /// Stream all coupons claimed by current user
  Stream<QuerySnapshot> streamMyCoupons() {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('claimed_coupons')
        .snapshots();
  }

  /// Stream all coupons (used in HomeScreen)
  Stream<QuerySnapshot> streamAllCoupons() {
    return _firestore.collection('coupons').snapshots();
  }

  /// Claim a coupon and generate a unique QR code
  Future<String> claimCoupon(String couponId, Map<String, dynamic> coupon) async {
    final userId = _auth.currentUser!.uid;
    final uuid = const Uuid().v4();

    // ✅ Fetch full coupon details from Firestore (avoids null values)
    final couponDoc = await _firestore.collection('coupons').doc(couponId).get();
    final couponData = couponDoc.data() ?? {};

    // QR data format: userId|couponId|randomUuid|timestamp
    final qrData =
        "$userId|$couponId|$uuid|${DateTime.now().millisecondsSinceEpoch}";

    // Save in user's claimed_coupons
    final claimRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('claimed_coupons')
        .doc(couponId);

    await claimRef.set({
      'title': couponData['title'] ?? '',
      'discount': couponData['discount'] ?? '',
      'expiryIso': couponData['expiryIso'] ?? '',
      'description': couponData['description'] ?? '',
      'images': couponData['images'] ?? [],
      'category': couponData['category'] ?? '',
      'claimedAt': FieldValue.serverTimestamp(),
      'qrCode': qrData,
      'isUsed': false,
    });

    // Save also in global claims collection (for business scanning)
    final globalClaimRef = _firestore.collection('claims').doc(uuid);
    await globalClaimRef.set({
      'userId': userId,
      'couponId': couponId,
      'qrCode': qrData,
      'isUsed': false,
      'claimedAt': FieldValue.serverTimestamp(),
    });

    return qrData;
  }

  /// Mark coupon as redeemed (called after business scans QR)
  Future<void> redeemCoupon(String qrData) async {
    // find claim in global collection
    final query = await _firestore
        .collection('claims')
        .where('qrCode', isEqualTo: qrData)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final claimDoc = query.docs.first;

      // Update global claim
      await claimDoc.reference.update({
        'isUsed': true,
        'redeemedAt': FieldValue.serverTimestamp(),
      });

      // Also update in user's claimed_coupons
      final userId = claimDoc['userId'];
      final couponId = claimDoc['couponId'];
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('claimed_coupons')
          .doc(couponId)
          .update({'isUsed': true, 'redeemedAt': FieldValue.serverTimestamp()});
    }
  }
}
