import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/empty_view.dart';

/// The favourites grid. Reads the list straight from shared_preferences.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Product> favourites = ref.watch(favoritesProvider);

    if (favourites.isEmpty) {
      return EmptyView(
        icon: Icons.favorite_border,
        title: 'No saved pieces yet',
        message: 'Tap the heart on any piece to keep it here.',
        action: TextButton(
          onPressed: () => DefaultTabController.of(context).animateTo(0),
          child: const Text('Go to the shop'),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: favourites.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = favourites[index];
        return ProductCard(
          product: product,
          onTap: () =>
              context.push(AppRoutes.productDetails(product.id), extra: product),
        );
      },
    );
  }
}
