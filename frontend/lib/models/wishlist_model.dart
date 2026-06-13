class WishlistItem {
  final int wishlistId;
  final int productId;
  final String name;
  final double price;
  final String imageUrl;
  final String brand;
  final double rating;
  final int stock;
  final String category;
  final String addedAt;

  WishlistItem({
    required this.wishlistId,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.brand,
    required this.rating,
    required this.stock,
    required this.category,
    required this.addedAt,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      wishlistId: json['wishlist_id'],
      productId:  json['product_id'],
      name:       json['name'] ?? '',
      price:      double.tryParse(json['price'].toString()) ?? 0.0,
      imageUrl:   json['image_url'] ?? '',
      brand:      json['brand'] ?? '',
      rating:     double.tryParse(json['rating'].toString()) ?? 0.0,
      stock:      json['stock'] ?? 0,
      category:   json['category'] ?? '',
      addedAt:    json['added_at'] ?? '',
    );
  }
}
