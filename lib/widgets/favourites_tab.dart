import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/app_router.dart';
import '../models/product.dart';
import '../providers/favourites_provider.dart';
import 'product_grid_card.dart';
import 'status_view.dart';

/// The favourites grid. Reads the list straight from shared_preferences.
class FavouritesTab extends ConsumerWidget {
  const FavouritesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Product> favourites = ref.watch(favouritesProvider);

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
        return ProductGridCard(
          product: product,
          onTap: () =>
              context.push(AppRoutes.productDetails(product.id), extra: product),
        );
      },
    );
  }
}
