class CartItem {
  final int cartId;
  final int productId;
  final String name;
  final double price;
  final String imageUrl;
  final String brand;
  int quantity;
  final double subtotal;

  CartItem({
    required this.cartId,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.brand,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartId:    json['cart_id'],
      productId: json['product_id'],
      name:      json['name'] ?? '',
      price:     double.tryParse(json['price'].toString()) ?? 0.0,
      imageUrl:  json['image_url'] ?? '',
      brand:     json['brand'] ?? '',
      quantity:  json['quantity'] ?? 1,
      subtotal:  double.tryParse(json['subtotal'].toString()) ?? 0.0,
    );
  }
}
