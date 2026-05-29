import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';
import '../utils/constants.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedSize;
  int _selectedColour = 0;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.isNotEmpty
        ? widget.product.sizes.first
        : 'M';
  }

  void _addToCart() {
    context.read<CartProvider>().addItem(
          widget.product,
          size: _selectedSize,
          colour: widget.product.colours.isNotEmpty
              ? widget.product.colours[_selectedColour]
              : null,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.product.name} added to cart'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 1),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Wishlist toggle (persists to Firestore)
          Consumer<ProductProvider>(
            builder: (_, pp, __) => IconButton(
              icon: Icon(
                product.isFavourite
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: product.isFavourite
                    ? Colors.red
                    : AppColors.textGrey,
              ),
              onPressed: () => pp.toggleWishlist(product),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image (from Firebase Storage / URL)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 300,
                width: double.infinity,
                child: product.image.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: product.image,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: AppColors.sidebar,
                          child: const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.primary)),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.sidebar,
                          child: const Icon(Icons.checkroom,
                              size: 100, color: AppColors.primary),
                        ),
                      )
                    : Container(
                        color: AppColors.sidebar,
                        child: const Icon(Icons.checkroom,
                            size: 100, color: AppColors.primary),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Name & price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(product.name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                ),
                Text('Rs. ${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark)),
              ],
            ),
            const SizedBox(height: 8),

            // Stars
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < product.rating.floor()
                      ? Icons.star
                      : Icons.star_border,
                  color: AppColors.star,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Size selector
            const Text('Size',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark)),
            const SizedBox(height: 8),
            Row(
              children: product.sizes.map((size) {
                final selected = _selectedSize == size;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSize = size),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color:
                          selected ? AppColors.primary : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Center(
                      child: Text(size,
                          style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppColors.primary,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Colour selector
            if (product.colours.isNotEmpty) ...[
              const Text('Colours',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark)),
              const SizedBox(height: 8),
              Row(
                children: List.generate(product.colours.length, (i) {
                  final selected = _selectedColour == i;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedColour = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: product.colours[i],
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: AppColors.textDark, width: 2)
                            : null,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
            ],

            // Add to cart
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addToCart,
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Add to Cart',
                    style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
