import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/coupon_service.dart';
import '../widgets/coupon_card.dart';
import 'coupon_detail_screen.dart';
import '../widgets/drawer_widget.dart';
import 'map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = FirebaseAuth.instance;
  final _svc = CouponService();
  String _selectedCategory = "All";

  final List<String> _categories = [
    "All",
    "Cafe",
    "Electronics",
    "Groceries",
    "Salon",
    "Clothing",
    "Restaurants",
    "Pharmacy",
    "Travel",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const DrawerWidget(),
      appBar: AppBar(
        title: const Text("NearbyOFF"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: "Search Coupons",
            onPressed: () async {
              await showSearch<String>(
                context: context,
                delegate: CouponSearchDelegate(
                  svc: _svc,
                  selectedCategory: _selectedCategory == "All"
                      ? null
                      : _selectedCategory,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: "View Map",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔹 Horizontal category filter
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                    selectedColor: Colors.blue,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                );
              },
            ),
          ),

          // 🔹 Coupon List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('coupons').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No coupons available"));
                }

                var coupons = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  data['id'] = doc.id;
                  return data;
                }).toList();

                // Category filter
                if (_selectedCategory != "All") {
                  coupons = coupons
                      .where((c) =>
                          (c['category'] ?? "")
                              .toString()
                              .toLowerCase()
                              .contains(_selectedCategory.toLowerCase()))
                      .toList();
                }

                if (coupons.isEmpty) {
                  return const Center(child: Text("No coupons found"));
                }

                return ListView.builder(
                  itemCount: coupons.length,
                  itemBuilder: (context, index) {
                    final coupon = coupons[index];
                    final couponId = coupon['id'];

                    // Check if the current user claimed this coupon
                    final isClaimed = (coupon['claimedBy'] ?? [])
                        .contains(_auth.currentUser!.uid);

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CouponDetailScreen(coupon: coupon, svc: _svc),
                          ),
                        );
                      },
                      child: CouponCard(
                        id: couponId,
                        title: coupon['title'] ?? "No title",
                        discount: coupon['discount'] ?? "",
                        expiryIso: coupon['expiryIso'] ?? "",
                        description: coupon['description'] ?? "",
                        images: (coupon['images'] ?? []) as List<dynamic>,
                        isClaimed: isClaimed,
                        onClaim: isClaimed
                            ? null
                            : () async {
                                await _svc.claimCoupon(couponId, coupon);
                                setState(() {}); // Refresh UI
                              },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 🔍 Search Delegate with category filter
class CouponSearchDelegate extends SearchDelegate<String> {
  final CouponService svc;
  final String? selectedCategory;

  CouponSearchDelegate({required this.svc, this.selectedCategory});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, query),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildCouponResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildCouponResults();

  Widget _buildCouponResults() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('coupons').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No coupons available"));
        }

        var coupons = snapshot.data!.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();

        // Search filter
        if (query.isNotEmpty) {
          coupons = coupons
              .where((c) =>
                  (c['title'] ?? "")
                      .toString()
                      .toLowerCase()
                      .contains(query.toLowerCase()) ||
                  (c['description'] ?? "")
                      .toString()
                      .toLowerCase()
                      .contains(query.toLowerCase()))
              .toList();
        }

        // Category filter
        if (selectedCategory != null &&
            selectedCategory!.toLowerCase() != "all") {
          coupons = coupons
              .where((c) =>
                  (c['category'] ?? "")
                      .toString()
                      .toLowerCase()
                      .contains(selectedCategory!.toLowerCase()))
              .toList();
        }

        if (coupons.isEmpty) {
          return const Center(child: Text("No matching coupons"));
        }

        return ListView.builder(
          itemCount: coupons.length,
          itemBuilder: (context, index) {
            final coupon = coupons[index];
            final couponId = coupon['id'];
            final isClaimed = (coupon['claimedBy'] ?? [])
                .contains(FirebaseAuth.instance.currentUser!.uid);

            return CouponCard(
              id: couponId,
              title: coupon['title'] ?? "No title",
              discount: coupon['discount'] ?? "",
              expiryIso: coupon['expiryIso'] ?? "",
              description: coupon['description'] ?? "",
              images: (coupon['images'] ?? []) as List<dynamic>,
              isClaimed: isClaimed,
              onClaim: isClaimed
                  ? null
                  : () async {
                      await svc.claimCoupon(couponId, coupon);

                      // force rebuild
                      Future.delayed(const Duration(milliseconds: 100), () {
                        showSuggestions(context);
                      });
                    },
            );
          },
        );
      },
    );
  }
}
