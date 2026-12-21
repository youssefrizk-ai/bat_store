import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/product.dart';
import '../providers/settings_provider.dart';
import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/product_details_screen.dart';

/// Every path of the app in one place.
class AppRoutes {
  const AppRoutes._();

  static const String onboarding = '/onboarding';
  static const String home = '/home';

  static String productDetails(int id) => '/home/product/$id';
}

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref<GoRouter> ref) {
  // The guard has to run again as soon as onboarding finishes.
  final ValueNotifier<int> refresh = ValueNotifier<int>(0);
  ref.listen<Settings>(settingsProvider, (Settings? previous, Settings next) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final bool onboardingDone = ref.read(settingsProvider).onboardingDone;
      final bool goingToOnboarding =
          state.matchedLocation == AppRoutes.onboarding;

      // Route guard: nothing except onboarding opens before the form is done.
      if (!onboardingDone) {
        return goingToOnboarding ? null : AppRoutes.onboarding;
      }
      if (goingToOnboarding) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (BuildContext context, GoRouterState state) =>
            const HomeScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'product/:id',
            builder: (BuildContext context, GoRouterState state) {
              final Object? extra = state.extra;
              return ProductDetailsScreen(
                productId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                product: extra is Product ? extra : null,
              );
            },
          ),
        ],
      ),
    ],
  );
});
