import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/cart_sheet.dart';
import '../widgets/products_tab.dart';
import 'favorites_screen.dart';

/// Screen 2: the shop. The clothes and the saved pieces are the two tabs.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AuthState auth = ref.watch(authProvider);
    final ThemeMode themeMode = ref.watch(themeProvider);
    final int cartCount = ref.watch(cartCountProvider);
    final bool isDark = themeMode == ThemeMode.dark;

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
                'Hi, ${auth.name}',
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
              tooltip: isDark ? 'Use light theme' : 'Use dark theme',
              onPressed: () => ref.read(themeProvider.notifier).toggle(),
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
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
            FavoritesScreen(),
          ],
        ),
      ),
    );
  }
}
