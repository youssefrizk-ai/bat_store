import 'package:flutter/material.dart';

import '../models/product.dart';

/// The price of a product, with the old price crossed out when it is discounted.
class ProductPrice extends StatelessWidget {
  const ProductPrice({
    super.key,
    required this.product,
    this.large = false,
  });

  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? priceStyle =
        (large ? theme.textTheme.titleLarge : theme.textTheme.titleMedium)
            ?.copyWith(color: theme.colorScheme.primary);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Flexible(
          child: Text(
            '\$${product.finalPrice.toStringAsFixed(2)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: priceStyle,
          ),
        ),
        if (product.hasDiscount) ...<Widget>[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '\$${product.price.toStringAsFixed(2)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
