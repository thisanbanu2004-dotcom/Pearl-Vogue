import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/sidebar_product_tile.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Women';
  int    _navIndex = 0;

  @override
  void initState() {
    super.initState();
    // Fetch products and load cart/wishlist on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pp = context.read<ProductProvider>();
      final cart = context.read<CartProvider>();
      Future.microtask(() async {
        await pp.fetchProducts();
        await pp.loadWishlist();
        await cart.loadCart(pp.products);
      });
    });
  }

  void _addToCart(Product product) {
    context.read<CartProvider>().addItem(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _toggleFav(Product product) {
    context.read<ProductProvider>().toggleWishlist(product);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(child: _buildMain()),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── Sidebar ────────────────────────────────────────────────
  Widget _buildSidebar() {
    final categories = ['Women', 'Men', 'Kids', 'Sale'];
    return Container(
      width: 180,
      color: AppColors.sidebar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.diamond_outlined,
                      color: Colors.white, size: 28),
                  SizedBox(height: 4),
                  Text('Pearl\nVogue',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          height: 1.2)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Collections',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textGrey,
                    letterSpacing: 1)),
          ),
          const SizedBox(height: 8),

          // Category list
          ...categories.map((cat) {
            final selected = cat == _selectedCategory;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: Container(
                margin: const EdgeInsets.fromLTRB(8, 2, 8, 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(cat,
                    style: TextStyle(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textDark,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 14)),
              ),
            );
          }),

          const Spacer(),

          // Sidebar product tiles (top picks)
          Consumer<ProductProvider>(
            builder: (_, pp, __) {
              final picks =
                  pp.products.take(3).toList();
              return Column(
                children: picks
                    .map((p) => SidebarProductTile(
                          product: p,
                          onTap: () => _openDetail(p),
                        ))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── Main content ───────────────────────────────────────────
  Widget _buildMain() {
    return Consumer<ProductProvider>(
      builder: (_, pp, __) {
        if (pp.isLoading) {
          return const Center(
              child:
                  CircularProgressIndicator(color: AppColors.primary));
        }

        final filtered = _selectedCategory == 'Sale'
            ? pp.products
            : pp.products
                .where((p) => p.category == _selectedCategory)
                .toList();

        return CustomScrollView(
          slivers: [
            // App bar
            SliverAppBar(
              backgroundColor: AppColors.background,
              floating: true,
              elevation: 0,
              automaticallyImplyLeading: false,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('New Collections',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  Text(_selectedCategory,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textGrey)),
                ],
              ),
              actions: [
                // Cart icon with badge
                Consumer<CartProvider>(
                  builder: (_, cart, __) => Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined,
                            color: AppColors.textDark),
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CartScreen())),
                      ),
                      if (cart.items.isNotEmpty)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                                color: AppColors.primaryDark,
                                shape: BoxShape.circle),
                            child: Text(
                              '${cart.items.length}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.person_outline,
                      color: AppColors.textDark),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProfileScreen())),
                ),
                const SizedBox(width: 4),
              ],
            ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      hintStyle: TextStyle(
                          color: AppColors.textGrey, fontSize: 13),
                      prefixIcon: Icon(Icons.search,
                          color: AppColors.primary, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
            ),

            // Product grid
            filtered.isEmpty
                ? SliverFillRemaining(
                    child: Center(
                      child: Text(
                          'No products in $_selectedCategory yet.',
                          style: const TextStyle(
                              color: AppColors.textGrey)),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => ProductCard(
                          product: filtered[i],
                          onAddToCart: () => _addToCart(filtered[i]),
                          onFavourite: () => _toggleFav(filtered[i]),
                          onTap: () => _openDetail(filtered[i]),
                        ),
                        childCount: filtered.length,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                    ),
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        );
      },
    );
  }

  // ── Bottom Nav ─────────────────────────────────────────────
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _navIndex,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textGrey,
      onTap: (i) {
        setState(() => _navIndex = i);
        if (i == 1) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CartScreen()));
        } else if (i == 2) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()));
        }
      },
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined), label: 'Cart'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }

  void _openDetail(Product product) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product)));
  }
}
