import 'product.dart';

/// One page of products, as returned by the paginated products endpoint.
class ProductsPage {
  const ProductsPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  factory ProductsPage.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawProducts =
        json['products'] as List<dynamic>? ?? <dynamic>[];
    return ProductsPage(
      products: rawProducts
          .map((dynamic item) => Product.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }
}
