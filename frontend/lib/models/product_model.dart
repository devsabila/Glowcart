class Product {
  final int id;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final int stock;
  final double rating;
  final String brand;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.stock,
    required this.rating,
    required this.brand,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id:          json['id'],
      name:        json['name'] ?? '',
      price:       double.tryParse(json['price'].toString()) ?? 0.0,
      description: json['description'] ?? '',
      imageUrl:    json['image_url'] ?? '',
      stock:       json['stock'] ?? 0,
      rating:      double.tryParse(json['rating'].toString()) ?? 0.0,
      brand:       json['brand'] ?? '',
      category:    json['category'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'price': price,
    'description': description, 'image_url': imageUrl,
    'stock': stock, 'rating': rating, 'brand': brand, 'category': category,
  };
}
