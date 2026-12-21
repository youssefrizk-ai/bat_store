import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';

/// Round heart button that saves or removes one product.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.product,
    this.size = 40,
  });

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final bool isFavourite = ref.watch(
      favoritesProvider.select(
        (List<Product> items) =>
            items.any((Product item) => item.id == product.id),
      ),
    );

    return Material(
      color: theme.colorScheme.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => ref.read(favoritesProvider.notifier).toggle(product),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            isFavourite ? Icons.favorite : Icons.favorite_border,
            size: size * 0.5,
            color: isFavourite
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
