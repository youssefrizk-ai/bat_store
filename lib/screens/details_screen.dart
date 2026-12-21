import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../services/api_exception.dart';
import '../widgets/poster_image.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_price.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

/// Screen 3: the details of one product.
///
/// Normally the [Product] is passed in through go_router's `extra`, so the
/// screen never has to call the API again. When the route is opened by a link
/// the product is fetched by id instead.
class DetailsScreen extends ConsumerWidget {
  const DetailsScreen({
    super.key,
    required this.productId,
    this.product,
  });

  final int productId;
  final Product? product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Product? passedProduct = product;
    if (passedProduct != null) {
      return _DetailsView(product: passedProduct);
    }

    final AsyncValue<Product> details =
        ref.watch(productDetailsProvider(productId));

    return details.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (Object error, StackTrace stackTrace) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: error is ApiException
              ? error.message
              : 'Something went wrong. Please try again.',
          onRetry: () => ref.invalidate(productDetailsProvider(productId)),
        ),
      ),
      data: (Product loaded) => _DetailsView(product: loaded),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.product});

  final Product product;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  static const List<String> _sizes = <String>['S', 'M', 'L', 'XL'];

  String? _selectedSize;

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  _Gallery(product: product),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          product.title,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _Spec(
                              icon: Icons.category_outlined,
                              label: product.category,
                            ),
                            if (product.brand != null)
                              _Spec(
                                icon: Icons.sell_outlined,
                                label: product.brand!,
                              ),
                            _Spec(
                              icon: Icons.star_rounded,
                              label: product.rating.toStringAsFixed(1),
                              iconColor: context.appColors.rating,
                            ),
                            _Spec(
                              icon: Icons.inventory_2_outlined,
                              label: '${product.stock} in stock',
                              iconColor: product.stock > 0
                                  ? context.appColors.success
                                  : theme.colorScheme.error,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text('Size', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: <Widget>[
                            for (final String size in _sizes)
                              ChoiceChip(
                                label: Text(size),
                                selected: _selectedSize == size,
                                onSelected: (bool value) {
                                  setState(() => _selectedSize = size);
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Description',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _BottomBar(product: product, selectedSize: _selectedSize),
          ],
        ),
      ),
    );
  }
}

/// The image at the top, with the back and favourite buttons on top of it.
class _Gallery extends StatelessWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final List<String> images = product.images.isEmpty
        ? <String>[product.thumbnail]
        : product.images;
    final double width = MediaQuery.sizeOf(context).width;

    return SizedBox(
      height: 300,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                return SizedBox(
                  width: width,
                  child: PosterImage(url: images[index], fit: BoxFit.contain),
                );
              },
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: _CircleIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Back',
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.home);
                }
              },
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: FavoriteButton(product: product, size: 44),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: theme.colorScheme.onSurface),
      ),
    );
  }
}

/// A small pill with an icon and a short label.
class _Spec extends StatelessWidget {
  const _Spec({
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 15,
            color: iconColor ?? theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

/// Price on the left, save button on the right.
class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.product, this.selectedSize});

  final Product product;
  final String? selectedSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Price',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    ProductPrice(product: product, large: true),
                    if (selectedSize != null)
                      Text(
                        'Size $selectedSize',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: () {
                  ref.read(cartProvider.notifier).add(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added to cart')),
                  );
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(160, 52),
                ),
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add to cart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
