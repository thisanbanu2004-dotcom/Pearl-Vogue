import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';
import '../utils/constants.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Cart',
                style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios,
                  color: AppColors.textDark),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: cart.items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          size: 64, color: AppColors.primary),
                      SizedBox(height: 12),
                      Text('Your cart is empty',
                          style: TextStyle(color: AppColors.textGrey,
                              fontSize: 16)),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: cart.items.length,
                        itemBuilder: (_, i) =>
                            _buildCartItem(context, cart, cart.items[i]),
                      ),
                    ),
                    _buildSummary(context, cart),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildCartItem(
      BuildContext context, CartProvider cart, CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 70,
              height: 70,
              child: item.product.image.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: item.product.image,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: AppColors.sidebar,
                        child: const Icon(Icons.checkroom,
                            color: AppColors.primary),
                      ),
                    )
                  : Container(
                      color: AppColors.sidebar,
                      child: const Icon(Icons.checkroom,
                          color: AppColors.primary),
                    ),
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark)),
                const SizedBox(height: 4),
                if (item.selectedSize != null)
                  Text('Size: ${item.selectedSize}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textGrey)),
                const SizedBox(height: 4),
                Text('Rs. ${item.product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          // Quantity controls
          Column(
            children: [
              Row(
                children: [
                  _qtyButton(Icons.remove, () {
                    cart.updateQuantity(
                        item.product.id, item.quantity - 1);
                  }),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('${item.quantity}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark)),
                  ),
                  _qtyButton(Icons.add, () {
                    cart.updateQuantity(
                        item.product.id, item.quantity + 1);
                  }),
                ],
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () =>
                    cart.removeItem(item.product.id),
                child: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.sidebar,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.primaryDark),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3))
        ],
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal',
              'Rs. ${cart.subTotal.toStringAsFixed(2)}'),
          const SizedBox(height: 6),
          _summaryRow('Shipping', 'Rs. 200.00'),
          const Divider(height: 20),
          _summaryRow(
            'Total',
            'Rs. ${(cart.subTotal + 200).toStringAsFixed(2)}',
            bold: true,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _checkout(context, cart),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Place Order',
                  style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: bold ? AppColors.textDark : AppColors.textGrey,
      fontSize: bold ? 16 : 14,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }

  Future<void> _checkout(
      BuildContext context, CartProvider cart) async {
    final orderId = await cart.placeOrder();
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order placed! ID: $orderId'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
