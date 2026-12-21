import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../models/product.dart';
import '../models/products_page.dart';
import '../services/api_exception.dart';
import '../services/product_service.dart';

final Provider<ProductService> productServiceProvider =
    Provider<ProductService>((Ref<ProductService> ref) => ProductService());

/// What the shop screen needs to draw the list.
@immutable
class ProductsState {
  const ProductsState({
    this.products = const <Product>[],
    this.total = 0,
    this.category = '',
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Product> products;
  final int total;
  final String category;
  final bool isLoadingMore;

  /// Set when loading the *next* page failed; a first-page failure is an
  /// [AsyncError] on the provider instead.
  final String? loadMoreError;

  bool get hasMore => products.length < total;

  ProductsState copyWith({
    List<Product>? products,
    int? total,
    String? category,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return ProductsState(
      products: products ?? this.products,
      total: total ?? this.total,
      category: category ?? this.category,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : loadMoreError ?? this.loadMoreError,
    );
  }
}

/// Loads the clothes of one category page by page.
class ProductsNotifier extends AsyncNotifier<ProductsState> {
  String _category = clothingCategories.keys.first;

  @override
  Future<ProductsState> build() => _loadFirstPage();

  Future<ProductsState> _loadFirstPage() async {
    final ProductsPage page = await ref
        .read(productServiceProvider)
        .fetchProducts(category: _category, skip: 0);
    return ProductsState(
      products: page.products,
      total: page.total,
      category: _category,
    );
  }

  /// The chips at the top of the shop screen.
  Future<void> selectCategory(String category) async {
    if (category == _category) {
      return;
    }
    _category = category;
    state = const AsyncValue<ProductsState>.loading();
    state = await AsyncValue.guard<ProductsState>(_loadFirstPage);
  }

  /// The retry button on the error view.
  Future<void> retry() async {
    state = const AsyncValue<ProductsState>.loading();
    state = await AsyncValue.guard<ProductsState>(_loadFirstPage);
  }

  /// Called when the list is scrolled near the bottom.
  Future<void> loadMore() async {
    final ProductsState? current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }
    state = AsyncValue<ProductsState>.data(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );
    try {
      final ProductsPage page = await ref
          .read(productServiceProvider)
          .fetchProducts(category: _category, skip: current.products.length);
      state = AsyncValue<ProductsState>.data(
        current.copyWith(
          products: <Product>[...current.products, ...page.products],
          total: page.total,
          isLoadingMore: false,
        ),
      );
    } on ApiException catch (error) {
      state = AsyncValue<ProductsState>.data(
        current.copyWith(isLoadingMore: false, loadMoreError: error.message),
      );
    }
  }
}

final AsyncNotifierProvider<ProductsNotifier, ProductsState> productsProvider =
    AsyncNotifierProvider<ProductsNotifier, ProductsState>(ProductsNotifier.new);

/// Used by the details screen when it is opened from a link (no Product passed).
final FutureProviderFamily<Product, int> productDetailsProvider =
    FutureProvider.family<Product, int>((ref, int id) {
  return ref.watch(productServiceProvider).fetchProduct(id);
});
