import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ── Product ────────────────────────────────────────────────
class Product {
  final String id;
  final String name;
  final double price;
  final String image;      // Firebase Storage URL or https URL
  final double rating;
  final List<String> sizes;
  final List<Color> colours;
  final String category;   // 'Women' | 'Men' | 'Kids' etc.
  bool isFavourite;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.rating,
    required this.sizes,
    required this.colours,
    this.category = 'Women',
    this.isFavourite = false,
  });

  // ── Firestore → Product ────────────────────────────────────
  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      image: data['image'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      sizes: List<String>.from(data['sizes'] ?? []),
      colours: (data['colours'] as List<dynamic>?)
              ?.map((c) => Color(c as int))
              .toList() ??
          [],
      category: data['category'] ?? 'Women',
      isFavourite: data['isFavourite'] ?? false,
    );
  }

  // ── Product → Firestore ────────────────────────────────────
  Map<String, dynamic> toFirestore() => {
        'name': name,
        'price': price,
        'image': image,
        'rating': rating,
        'sizes': sizes,
        'colours': colours.map((c) => c.toARGB32()).toList(),
        'category': category,
        'isFavourite': isFavourite,
      };
}

// ── Cart Item ──────────────────────────────────────────────
class CartItem {
  final Product product;
  int quantity;
  String? selectedSize;
  Color? selectedColour;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedSize,
    this.selectedColour,
  });

  double get total => product.price * quantity;

  // ── Firestore ↔ CartItem ────────────────────────────────────
  Map<String, dynamic> toFirestore() => {
        'productId': product.id,
        'productName': product.name,
        'productImage': product.image,
        'productPrice': product.price,
        'quantity': quantity,
        'selectedSize': selectedSize,
        'selectedColour': selectedColour?.toARGB32(),
      };

  factory CartItem.fromFirestore(
      Map<String, dynamic> data, Product product) {
    return CartItem(
      product: product,
      quantity: data['quantity'] ?? 1,
      selectedSize: data['selectedSize'],
      selectedColour: data['selectedColour'] != null
          ? Color(data['selectedColour'] as int)
          : null,
    );
  }
}
