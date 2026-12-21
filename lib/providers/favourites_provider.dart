import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../services/storage_service.dart';
import 'settings_provider.dart';

/// The list of favourite products, kept in shared_preferences as JSON.
class FavouritesNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    return storage.favouriteProducts.map((String raw) {
      return Product.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }).toList();
  }

  bool isFavourite(int productId) {
    return state.any((Product product) => product.id == productId);
  }

  Future<void> toggle(Product product) async {
    final List<Product> next = isFavourite(product.id)
        ? state.where((Product item) => item.id != product.id).toList()
        : <Product>[...state, product];
    state = next;
    await ref.read(storageServiceProvider).saveFavouriteProducts(
          next
              .map((Product item) => jsonEncode(item.toJson()))
              .toList(),
        );
  }
}

final NotifierProvider<FavouritesNotifier, List<Product>> favouritesProvider =
    NotifierProvider<FavouritesNotifier, List<Product>>(FavouritesNotifier.new);
