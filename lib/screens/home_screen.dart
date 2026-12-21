import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cart_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/cart_sheet.dart';
import '../widgets/favourites_tab.dart';
import '../widgets/products_tab.dart';

/// Screen 2: the shop. Products and favourites are the two tabs.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final Settings settings = ref.watch(settingsProvider);
    final int cartCount = ref.watch(cartCountProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text('Bat Store'),
              Text(
                'Hi, ${settings.name}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            IconButton(
              tooltip: 'Cart',
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (BuildContext context) => const CartSheet(),
              ),
              icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
            IconButton(
              tooltip: settings.darkMode ? 'Use light theme' : 'Use dark theme',
              onPressed: () =>
                  ref.read(settingsProvider.notifier).toggleDarkMode(),
              icon: Icon(
                settings.darkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
            const SizedBox(width: 4),
          ],
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'Shop'),
              Tab(text: 'Saved'),
            ],
          ),
        ),
        body: const TabBarView(
          children: <Widget>[
            ProductsTab(),
            FavouritesTab(),
          ],
        ),
      ),
    );
  }
}
