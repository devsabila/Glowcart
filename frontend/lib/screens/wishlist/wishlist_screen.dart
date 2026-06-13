import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../product/product_detail_screen.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null) context.read<WishlistProvider>().fetchWishlist(token);
    });
  }

  Future<void> _removeItem(int wishlistId) async {
    final token = context.read<AuthProvider>().token ?? '';
    final ok = await context.read<WishlistProvider>().removeFromWishlist(wishlistId, token);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Removed from wishlist.' : 'Failed to remove.'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _addToCart(int productId) async {
    final token = context.read<AuthProvider>().token ?? '';
    final ok = await context.read<CartProvider>().addToCart(productId, token);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Added to cart!' : 'Failed to add to cart.'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _clearWishlist() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Wishlist'),
        content: const Text('Remove all items from your wishlist?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final token = context.read<AuthProvider>().token ?? '';
    await context.read<WishlistProvider>().clearWishlist(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Consumer<WishlistProvider>(
            builder: (_, provider, __) => provider.items.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.delete_sweep_outlined),
                    onPressed: _clearWishlist,
                    tooltip: 'Clear All',
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Consumer<WishlistProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (provider.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 80, color: AppColors.accent),
                  const SizedBox(height: 16),
                  const Text('Your wishlist is empty',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  const Text('Save products you love by tapping the heart icon.',
                      style: TextStyle(color: AppColors.textMid),
                      textAlign: TextAlign.center),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final item = provider.items[index];
              return Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        product: Product(
                          id: item.productId,
                          name: item.name,
                          price: item.price,
                          description: '',
                          imageUrl: item.imageUrl,
                          stock: item.stock,
                          rating: item.rating,
                          brand: item.brand,
                          category: item.category,
                        ),
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        // Product image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            item.imageUrl,
                            width: 80, height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 80, height: 80,
                              color: AppColors.accent.withValues(alpha: 0.2),
                              child: const Icon(Icons.spa, color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text(item.brand,
                                  style: const TextStyle(color: AppColors.textMid, fontSize: 12)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.star, size: 13, color: Colors.amber),
                                  Text(' ${item.rating}',
                                      style: const TextStyle(fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('PKR ${item.price.toStringAsFixed(0)}',
                                  style: const TextStyle(color: AppColors.primary,
                                      fontWeight: FontWeight.bold, fontSize: 15)),
                            ],
                          ),
                        ),
                        // Actions column
                        Column(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.shopping_bag_outlined,
                                  color: AppColors.primary),
                              onPressed: () => _addToCart(item.productId),
                              tooltip: 'Add to Cart',
                            ),
                            IconButton(
                              icon: const Icon(Icons.favorite,
                                  color: AppColors.error),
                              onPressed: () => _removeItem(item.wishlistId),
                              tooltip: 'Remove',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
