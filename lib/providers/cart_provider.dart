import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';
import 'settings_provider.dart';

/// The cart, kept in shared_preferences so it survives a restart.
class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    return storage.cartItems.map((String raw) {
      return CartItem.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }).toList();
  }

  Future<void> add(Product product) async {
    final int index =
        state.indexWhere((CartItem item) => item.product.id == product.id);
    final List<CartItem> next = List<CartItem>.of(state);
    if (index == -1) {
      next.add(CartItem(product: product, quantity: 1));
    } else {
      next[index] = next[index].copyWith(quantity: next[index].quantity + 1);
    }
    await _save(next);
  }

  Future<void> remove(int productId) async {
    await _save(
      state.where((CartItem item) => item.product.id != productId).toList(),
    );
  }

  Future<void> _save(List<CartItem> items) async {
    state = items;
    await ref.read(storageServiceProvider).saveCartItems(
          items.map((CartItem item) => jsonEncode(item.toJson())).toList(),
        );
  }
}

final NotifierProvider<CartNotifier, List<CartItem>> cartProvider =
    NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

/// How many pieces are in the cart, for the badge on the app bar.
final Provider<int> cartCountProvider = Provider<int>((Ref<int> ref) {
  return ref.watch(cartProvider).fold<int>(
        0,
        (int sum, CartItem item) => sum + item.quantity,
      );
});
