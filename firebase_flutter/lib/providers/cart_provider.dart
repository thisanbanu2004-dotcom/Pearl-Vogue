import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import '../utils/constants.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _db   = FirebaseFirestore.instance;
  final FirebaseAuth      _auth = FirebaseAuth.instance;

  List<CartItem> _items = [];
  List<CartItem> get items => _items;

  double get subTotal => _items.fold(0, (s, i) => s + i.total);

  String? get _uid => _auth.currentUser?.uid;

  // ── Load cart from Firestore ───────────────────────────────
  Future<void> loadCart(List<Product> allProducts) async {
    if (_uid == null) return;
    final snap = await _db
        .collection(Collections.users)
        .doc(_uid)
        .collection(Collections.cart)
        .get();

    _items = snap.docs.map((doc) {
      final data = doc.data();
      final product = allProducts.firstWhere(
        (p) => p.id == data['productId'],
        orElse: () => Product(
          id: data['productId'],
          name: data['productName'] ?? '',
          price: (data['productPrice'] as num?)?.toDouble() ?? 0,
          image: data['productImage'] ?? '',
          rating: 0,
          sizes: [],
          colours: [],
        ),
      );
      return CartItem.fromFirestore(data, product);
    }).toList();

    notifyListeners();
  }

  // ── Add item ───────────────────────────────────────────────
  Future<void> addItem(Product product,
      {String? size, Color? colour}) async {
    final existing = _items.where((c) => c.product.id == product.id);
    if (existing.isNotEmpty) {
      existing.first.quantity++;
    } else {
      _items.add(CartItem(
        product: product,
        selectedSize: size,
        selectedColour: colour,
      ));
    }
    notifyListeners();
    await _syncCartToFirestore();
  }

  // ── Remove item ────────────────────────────────────────────
  Future<void> removeItem(String productId) async {
    _items.removeWhere((c) => c.product.id == productId);
    notifyListeners();
    await _syncCartToFirestore();
  }

  // ── Update quantity ────────────────────────────────────────
  Future<void> updateQuantity(String productId, int qty) async {
    if (qty <= 0) {
      await removeItem(productId);
      return;
    }
    final item = _items.firstWhere((c) => c.product.id == productId);
    item.quantity = qty;
    notifyListeners();
    await _syncCartToFirestore();
  }

  // ── Clear cart (after checkout) ────────────────────────────
  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();
    if (_uid == null) return;
    final colRef = _db
        .collection(Collections.users)
        .doc(_uid)
        .collection(Collections.cart);
    final snap = await colRef.get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ── Place order ────────────────────────────────────────────
  Future<String> placeOrder() async {
    if (_uid == null) throw Exception('Not signed in');
    final orderRef = _db.collection(Collections.orders).doc();
    await orderRef.set({
      'userId': _uid,
      'items': _items.map((i) => i.toFirestore()).toList(),
      'total': subTotal,
      'status': 'placed',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await clearCart();
    return orderRef.id;
  }

  // ── Sync local state → Firestore ──────────────────────────
  Future<void> _syncCartToFirestore() async {
    if (_uid == null) return;
    final colRef = _db
        .collection(Collections.users)
        .doc(_uid)
        .collection(Collections.cart);

    // Delete existing, re-write (simple strategy for small carts)
    final snap = await colRef.get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    for (final item in _items) {
      batch.set(colRef.doc(item.product.id), item.toFirestore());
    }
    await batch.commit();
  }
}
