# Bat Store — Flutter Final Project

Bat Store is a small online clothes shop built with Flutter. It talks to the real
[DummyJSON](https://dummyjson.com/products) API using its clothing categories
(`mens-shirts`, `mens-shoes`, `womens-dresses`, `womens-shoes`, `tops`,
`womens-bags`), so everything on screen is clothing.

The user fills in a short form on the login screen, browses one clothing section
at a time as a grid that loads more as it scrolls, opens a piece to see its
images, size chips, brand, price, rating and description, adds it to the cart,
and finds the cart still there after the app is closed and reopened. Favourites
are saved the same way, and the light / dark choice is remembered too.

Built with Flutter, Riverpod, go_router, dio and shared_preferences.

## Screens

| # | Screen | File | What it does |
|---|--------|------|--------------|
| 1 | Login | `lib/screens/login_screen.dart` | Name + email form with validation. The route guard keeps every other screen closed until it is submitted. |
| 2 | Home | `lib/screens/home_screen.dart` | Two tabs: the shop (category chips, paginated grid, loading / error / empty states) and the saved pieces. Cart button with a live count and the theme toggle in the app bar. |
| 3 | Product details | `lib/screens/details_screen.dart` | Opened with go_router and receives the whole `Product` object as `extra`. Shows images, size chips, brand, price, rating, stock and description, plus an **Add to cart** button. |
| — | Cart sheet | `lib/widgets/cart_sheet.dart` | A modal bottom sheet, not a screen: the added pieces, a delete button for each and the total. |

Flow: `/login` → `/home` → `/home/product/:id`. The cart opens as a sheet from
the app bar and the saved pieces live in the second tab, so there is no fourth
screen to maintain.

## Packages used

| Package | Version | Why |
|---------|---------|-----|
| `flutter_riverpod` | ^2.6.1 | State management (required by the course). |
| `go_router` | ^14.6.2 | Declarative navigation, nested routes and the `redirect` route guard. |
| `dio` | ^5.7.0 | HTTP client for the DummyJSON API. |
| `shared_preferences` | ^2.3.3 | Persists the cart, the login, the theme choice and the saved pieces on the device. |
| `flutter_lints` | ^5.0.0 | The lint set used by `flutter analyze`. |

No other runtime packages are used.

## How state flows (Riverpod)

All business logic lives in providers, never in widgets:

* `storageServiceProvider` — holds the `SharedPreferences` wrapper. It is
  overridden once in `main()` after the plugin has opened.
* `authProvider` (`NotifierProvider`) — onboarding flag, name, email and
  dark mode. `completeOnboarding()` writes to shared_preferences and updates the
  state; the router listens to it and lets the user in.
* `cartProvider` (`NotifierProvider`) — the cart lines (product + quantity),
  stored as JSON strings in shared_preferences, so the cart survives a restart.
  `cartCountProvider` derives the badge number from it.
* `favoritesProvider` (`NotifierProvider`) — the favourite products, stored the
  same way.
* `productsProvider` (`AsyncNotifierProvider`) — the product list: first page,
  search, `loadMore()` for pagination and `retry()`. Loading, error and data are
  one `AsyncValue`, so the UI switches between them with `when(...)`.
* `productDetailsProvider` (`FutureProvider.family`) — only used when the details
  route is opened by a link and there is no `Product` to pass.

Widgets are `ConsumerWidget` / `ConsumerStatefulWidget` and read state with
`ref.watch`. Plain `StatelessWidget`s are used wherever no state is needed
(`ProductTile`, `ProductGridCard`, `ProductPrice`, `LoadingView`, ...).

## Folder structure

```
lib/
  main.dart                  app start, opens shared_preferences
  app.dart                   MaterialApp.router + themes
  core/
    constants.dart           API base URL, page size, clothing categories
  models/
    product.dart             Product + fromJson / toJson
    products_page.dart       one page of results (products, total, skip, limit)
    cart_item.dart           one cart line: product + quantity
  providers/
    prefs_provider.dart      the StorageService override
    auth_provider.dart       onboarding flag, name, email
    theme_provider.dart      light / dark mode
    products_provider.dart   category list, pagination, single product
    favorites_provider.dart  saved pieces
    cart_provider.dart       cart list + badge count
  router/
    app_router.dart          routes and the redirect guard
  screens/
    login_screen.dart        the validated form
    home_screen.dart         app bar, cart, theme toggle, two tabs
    details_screen.dart      one product
    favorites_screen.dart    the Saved tab
  services/
    api_exception.dart       ApiException + ApiErrorType
    product_service.dart     every dio call
    storage_service.dart     every shared_preferences call
  theme/
    app_theme.dart           ThemeData light + dark, AppColors extension
  widgets/
    products_tab.dart        category chips + grid + footer
    product_card.dart        one grid cell (Column + Stack)
    poster_image.dart        Image.network + Image.asset placeholder
    product_price.dart       price with the old price crossed out
    favorite_button.dart     the heart button
    cart_sheet.dart          modal bottom sheet + ListView.builder
    loading_view.dart        the spinner
    error_view.dart          the message + Try again
    empty_view.dart          the empty state
assets/images/               logo.png, placeholder.png
docs/screenshots/            the screenshots, linked below
```

## Where each mandatory requirement lives

1. **Screens and navigation** — three screens; `lib/router/app_router.dart` declares
   `/onboarding`, `/home` and `/home/product/:id`; the product is passed with
   `context.push(..., extra: product)` and read with `state.extra`; the
   `redirect` callback is the route guard.
2. **Layouts** — `Column` and `Expanded` in `products_tab.dart`; `Row` in
   `product_card.dart`, `cart_sheet.dart`, `product_price.dart` and the
   details bottom bar; `Stack` in `product_card.dart`, `cart_sheet.dart`
   and the details `_Gallery`; `GridView.builder` for favourites,
   `SliverGrid.builder` for the shop, and `ListView.builder` for the cart lines.
   Every screen scrolls, titles are `maxLines` + ellipsis, and wide layouts are
   capped with `ConstrainedBox`, so there is no overflow on small or large
   screens.
3. **Form** — `login_screen.dart`: `Form`, `GlobalKey<FormState>`, two
   `TextFormField`s with `validator`s that return clear messages ("Please enter
   your name.", "Enter a valid email, for example name@example.com.").
4. **Networking** — `lib/services/product_service.dart` holds every dio call;
   `Product.fromJson` and `ProductsPage.fromJson` build the models;
   `DioException` is converted (in `api_exception.dart` / `product_service.dart`)
   to an `ApiException` that separates
   `noConnection`, `timeout` and `server` errors, and the UI shows that message
   with a **Try again** button (`error_view.dart`, `_ListFooter`);
   `loadMore()` is triggered by the scroll controller near the bottom of the
   list.
5. **Local storage** — `storage_service.dart` + `prefs_provider.dart` +
   `auth_provider.dart` + `theme_provider.dart` + `cart_provider.dart` +
   `favorites_provider.dart`. The **cart**, onboarding,
   theme and favourites are all restored on the next launch.
6. **Theming** — `lib/theme/app_theme.dart` defines light and dark `ThemeData`
   (colour scheme, text theme, card, input, button and chip themes) plus an
   `AppColors` `ThemeExtension`. Widgets read colours from the theme
   (`Theme.of(context).colorScheme`, `context.appColors`); there is no hardcoded
   `Color(...)` in any widget.
7. **Assets** — `assets/images/logo.png` and `assets/images/placeholder.png`,
   declared under `flutter: assets:` in `pubspec.yaml` and shown with
   `Image.asset`.

## Screenshots

These three are real screenshots of this build, taken from the Chrome build
(`flutter run -d chrome`) at phone size:

| Onboarding | Shop | Details |
|---|---|---|
| ![Onboarding](docs/screenshots/01-onboarding.png) | ![Shop](docs/screenshots/02-home.png) | ![Details](docs/screenshots/03-details.png) |

Still worth adding from your own phone or emulator (put them in
`docs/screenshots/` and add them to the table):

- `04-favourites.png` — the Saved tab with a few pieces
- `05-cart-sheet.png` — the cart sheet with a few pieces and the total
- `06-dark-mode.png` — the same grid in dark mode
- `07-error-retry.png` — the error state with the retry button (turn off the
  network to get it)

## The cart

Tapping **Add to cart** on the details screen calls `cartProvider.add(product)`.
The app bar bag icon shows the live count (`cartCountProvider`) and opens
`CartSheet`, a `showModalBottomSheet` with every line, a delete button and the
total. Each change is written to shared_preferences immediately, so closing and
reopening the app keeps the cart.

## A note on size

DummyJSON has no `size` field on its products. The size chips on the details
screen (S / M / L / XL) are a local choice in the app: the tapped size is shown
next to the price. Everything else on that screen (brand, price, discount,
rating, stock, description, images) comes from the API.

## Running it in Chrome (no Android setup needed)

The `web/` folder is included, so if the Android toolchain is not ready yet:

```bash
flutter run -d chrome
```

Everything works the same; the cart and favourites are stored in the browser's
local storage instead of the phone.

## Run it

```bash
flutter pub get
flutter run
```

`flutter analyze` should report no errors. `flutter build apk --release` needs
the Android SDK installed (`flutter doctor` must show a green Android toolchain).

## The built APK

The release APK built from this exact code is in
`release/bat_store-arm64-v8a-release.apk` (18.3 MB, arm64, minSdk 24). It is
signed with the debug key, which is what `flutter build apk --release` does
without a keystore, so it installs by sideloading (allow "install unknown apps").

## Publish it

```bash
git init
git add .
git commit -m "Flutter final project: product catalogue"
git branch -M main
git remote add origin https://github.com/<your-username>/shop_catalog.git
git push -u origin main
```

Then create a release on GitHub, attach the APK from
`build/app/outputs/flutter-apk/app-release.apk`, and paste the release link in
the submission.
