import 'package:flutter/material.dart';

// ── Brand Colors ───────────────────────────────────────────
class AppColors {
  static const primary     = Color(0xFFE8A0A0); // soft rose
  static const primaryDark = Color(0xFFD97B7B);
  static const background  = Color(0xFFFFF5F5);
  static const card        = Colors.white;
  static const textDark    = Color(0xFF2D2D2D);
  static const textGrey    = Color(0xFF888888);
  static const star        = Color(0xFFFFB300);
  static const sidebar     = Color(0xFFFFEBEB);
}

// ── Firestore collection names ─────────────────────────────
class Collections {
  static const products = 'products';
  static const users    = 'users';
  static const orders   = 'orders';

  // Sub-collections under users/{uid}/
  static const cart      = 'cart';
  static const wishlist  = 'wishlist';
}
