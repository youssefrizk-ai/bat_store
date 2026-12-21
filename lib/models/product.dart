/// One product returned by https://dummyjson.com/products.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.images,
    this.brand,
    this.discountPercentage = 0,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int stock;
  final String thumbnail;
  final List<String> images;
  final String? brand;
  final double discountPercentage;

  /// Builds a [Product] from the JSON map the API sends back.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Unknown product',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      thumbnail: json['thumbnail'] as String? ?? '',
      images: (json['images'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic image) => image.toString())
          .toList(),
      brand: json['brand'] as String?,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Used to keep favourites inside shared_preferences.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'rating': rating,
      'stock': stock,
      'thumbnail': thumbnail,
      'images': images,
      'brand': brand,
      'discountPercentage': discountPercentage,
    };
  }

  double get finalPrice => price - (price * discountPercentage / 100);

  bool get hasDiscount => discountPercentage > 0;
}
