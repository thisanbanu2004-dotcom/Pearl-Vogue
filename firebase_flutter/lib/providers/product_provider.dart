import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import '../utils/constants.dart';

class ProductProvider extends ChangeNotifier {
  final FirebaseFirestore _db   = FirebaseFirestore.instance;
  final FirebaseAuth      _auth = FirebaseAuth.instance;

  List<Product> _products = [];
  bool _isLoading = false;

  List<Product> get products  => _products;
  bool          get isLoading => _isLoading;

  String? get _uid => _auth.currentUser?.uid;

  // ── Fetch all products ─────────────────────────────────────
  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snap =
          await _db.collection(Collections.products).orderBy('name').get();
      _products = snap.docs.map(Product.fromFirestore).toList();

      // If collection is empty, seed with demo data
      if (_products.isEmpty) await _seedDemoProducts();
    } catch (e) {
      debugPrint('ProductProvider.fetchProducts error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  // ── Real-time stream ───────────────────────────────────────
  Stream<List<Product>> get productsStream => _db
      .collection(Collections.products)
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(Product.fromFirestore).toList());

  // ── Toggle wishlist (stored in user sub-collection) ────────
  Future<void> toggleWishlist(Product product) async {
    if (_uid == null) return;
    product.isFavourite = !product.isFavourite;
    notifyListeners();

    final ref = _db
        .collection(Collections.users)
        .doc(_uid)
        .collection(Collections.wishlist)
        .doc(product.id);

    if (product.isFavourite) {
      await ref.set({'productId': product.id, 'addedAt': FieldValue.serverTimestamp()});
    } else {
      await ref.delete();
    }
  }

  // ── Load saved wishlist for current user ──────────────────
  Future<void> loadWishlist() async {
    if (_uid == null) return;
    final snap = await _db
        .collection(Collections.users)
        .doc(_uid)
        .collection(Collections.wishlist)
        .get();
    final ids = snap.docs.map((d) => d.id).toSet();
    for (final p in _products) {
      p.isFavourite = ids.contains(p.id);
    }
    notifyListeners();
  }

  // ── Filter by category ─────────────────────────────────────
  List<Product> byCategory(String category) =>
      _products.where((p) => p.category == category).toList();

  // ── Seed Firestore with demo products (first run only) ─────
  Future<void> _seedDemoProducts() async {
    final demo = [
      {'name': 'Sharara Dress',     'price': 8999.09, 'rating': 4.0, 'image': 'https://images.unsplash.com/photo-1583391733956-3750e0ff4e8b?w=400', 'category': 'Women', 'sizes': ['M','L','XL'], 'colours': [0xFF8B4513, 0xFFD2691E]},
      {'name': 'Party Frock',       'price': 4900.99, 'rating': 5.0, 'image': 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=400', 'category': 'Women', 'sizes': ['S','M','L'],  'colours': [0xFFFFB6C1, 0xFFFFC0CB]},
      {'name': 'Shalwar Kurthi',    'price': 5900.99, 'rating': 4.0, 'image': 'https://images.unsplash.com/photo-1614252235316-8c857196f400?w=400', 'category': 'Women', 'sizes': ['M','L','XL'], 'colours': [0xFF4B0082, 0xFF800080]},
      {'name': 'Wedding Shoots',    'price': 5999.99, 'rating': 5.0, 'image': 'https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=400', 'category': 'Women', 'sizes': ['S','M','L'],  'colours': [0xFFF5F5DC, 0xFFFFFFE0]},
      {'name': 'Linen Coat',        'price': 7990.09, 'rating': 4.0, 'image': 'https://images.unsplash.com/photo-1548624313-0396c75e4b1a?w=400', 'category': 'Men',   'sizes': ['M','L','XL'], 'colours': [0xFF696969, 0xFF808080]},
      {'name': 'Linen Shirt',       'price': 3000.00, 'rating': 5.0, 'image': 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=400', 'category': 'Men',   'sizes': ['S','M','L'],  'colours': [0xFF6495ED, 0xFF87CEEB]},
      {'name': 'Kids Summer Dress', 'price': 2500.00, 'rating': 4.5, 'image': 'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=400', 'category': 'Kids',  'sizes': ['4Y','6Y','8Y'], 'colours': [0xFFFFD700, 0xFFFF8C00]},
    ];

    final batch = _db.batch();
    for (final d in demo) {
      final ref = _db.collection(Collections.products).doc();
      batch.set(ref, {
        ...d,
        'isFavourite': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();

    // Re-fetch after seeding
    final snap = await _db.collection(Collections.products).get();
    _products = snap.docs.map(Product.fromFirestore).toList();
  }
}
