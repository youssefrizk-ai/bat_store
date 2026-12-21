import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../core/constants.dart';
import '../models/product.dart';
import '../providers/products_provider.dart';
import '../services/api_exception.dart';
import 'product_card.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// The shop: category chips on top, then the paginated grid of clothes.
class ProductsTab extends ConsumerStatefulWidget {
  const ProductsTab({super.key});

  @override
  ConsumerState<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends ConsumerState<ProductsTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Pagination: ask for the next page when the grid is nearly at the bottom.
  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(productsProvider.notifier).loadMore();
    }
  }

  void _openDetails(Product product) {
    context.push(AppRoutes.productDetails(product.id), extra: product);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ProductsState> products = ref.watch(productsProvider);

    return Column(
      children: <Widget>[
        _CategoryChips(
          selected: products.valueOrNull?.category,
          onSelected: (String category) =>
              ref.read(productsProvider.notifier).selectCategory(category),
        ),
        Expanded(child: _buildBody(products)),
      ],
    );
  }

  Widget _buildBody(AsyncValue<ProductsState> products) {
    return products.when(
      loading: () => const LoadingView(),
      error: (Object error, StackTrace stackTrace) => ErrorView(
        message: error is ApiException
            ? error.message
            : 'Something went wrong. Please try again.',
        onRetry: () => ref.read(productsProvider.notifier).retry(),
      ),
      data: (ProductsState data) {
        if (data.products.isEmpty) {
          return const EmptyView(
            icon: Icons.checkroom,
            title: 'Nothing here yet',
            message: 'This section has no clothes right now.',
          );
        }
        // If the first page is too short to scroll, load the next one so the
        // user can always reach every item.
        WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
          if (!mounted || !_scrollController.hasClients) {
            return;
          }
          if (_scrollController.position.maxScrollExtent <= 0 && data.hasMore) {
            ref.read(productsProvider.notifier).loadMore();
          }
        });

        return CustomScrollView(
          controller: _scrollController,
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.62,
                ),
                itemCount: data.products.length,
                itemBuilder: (BuildContext context, int index) {
                  final Product product = data.products[index];
                  return ProductCard(
                    product: product,
                    onTap: () => _openDetails(product),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: _ListFooter(
                state: data,
                onRetry: () => ref.read(productsProvider.notifier).loadMore(),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The horizontal list of clothing categories.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<String, String>> entries =
        clothingCategories.entries.toList();

    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: entries.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final MapEntry<String, String> entry = entries[index];
          return ChoiceChip(
            label: Text(entry.value),
            selected: selected == entry.key,
            onSelected: (bool value) => onSelected(entry.key),
          );
        },
      ),
    );
  }
}

/// The last row of the grid: a spinner, a retry button or "end of list".
class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.onRetry});

  final ProductsState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    if (state.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          children: <Widget>[
            Text(
              state.loadMoreError!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.error),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.hasMore) {
      return const SizedBox(height: 32);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          'You have reached the end',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
