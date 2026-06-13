import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Sliver App Bar with product image
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  child: const Icon(Icons.spa, size: 80, color: AppColors.primary),
                ),
              ),
            ),
          ),
          // Product details
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24), topRight: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(product.category,
                        style: const TextStyle(color: AppColors.primary,
                            fontSize: 12, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(height: 10),

                  // Name + Brand
                  Text(product.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  Text('by ${product.brand}',
                      style: const TextStyle(color: AppColors.textMid, fontSize: 14)),
                  const SizedBox(height: 12),

                  // Rating + Stock
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      Text(' ${product.rating}  ',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('• ${product.stock} in stock',
                          style: const TextStyle(color: AppColors.textMid)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Price
                  Text('PKR ${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold,
                          color: AppColors.primary)),
                  const SizedBox(height: 20),

                  // Description
                  const Text('Description',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(product.description,
                      style: const TextStyle(color: AppColors.textMid,
                          height: 1.6, fontSize: 14)),
                  const SizedBox(height: 32),

                  // Add to Cart button
                  _AddToCartButton(product: product),
                  const SizedBox(height: 12),
                  _WishlistButton(product: product),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddToCartButton extends StatefulWidget {
  final Product product;
  const _AddToCartButton({required this.product});
  @override
  State<_AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<_AddToCartButton> {
  bool _adding = false;

  Future<void> _addToCart() async {
    setState(() => _adding = true);
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final success = await context.read<CartProvider>().addToCart(widget.product.id, token);
    if (!mounted) return;
    setState(() => _adding = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Added to cart!' : 'Failed to add.'),
        backgroundColor: success ? AppColors.success : AppColors.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _adding ? null : _addToCart,
      icon: _adding
          ? const SizedBox(width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : const Icon(Icons.shopping_bag_outlined),
      label: Text(_adding ? 'Adding...' : 'Add to Cart'),
    );
  }
}

// ── Wishlist toggle button ──────────────────────────────────
class _WishlistButton extends StatefulWidget {
  final Product product;
  const _WishlistButton({required this.product});
  @override
  State<_WishlistButton> createState() => _WishlistButtonState();
}

class _WishlistButtonState extends State<_WishlistButton> {
  bool _loading = false;

  Future<void> _toggle() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final wishlist = context.read<WishlistProvider>();
    setState(() => _loading = true);

    String? msg;
    bool isNowAdded;
    if (wishlist.isWishlisted(widget.product.id)) {
      final ok = await wishlist.removeByProductId(widget.product.id, token);
      msg = ok ? 'Removed from wishlist.' : 'Failed to remove.';
      isNowAdded = !ok;
    } else {
      final err = await wishlist.addToWishlist(widget.product.id, token);
      msg = err ?? 'Added to wishlist!';
      isNowAdded = err == null;
    }

    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isNowAdded ? AppColors.success : AppColors.error,
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final wishlisted = context.watch<WishlistProvider>().isWishlisted(widget.product.id);
    return OutlinedButton.icon(
      onPressed: _loading ? null : _toggle,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: _loading
          ? const SizedBox(width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
          : Icon(wishlisted ? Icons.favorite : Icons.favorite_border),
      label: Text(wishlisted ? 'Remove from Wishlist' : 'Add to Wishlist'),
    );
  }
}
