import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around [SharedPreferences] so widgets and providers never
/// touch the plugin directly.
class StorageService {
  StorageService._(this._preferences);

  final SharedPreferences _preferences;

  static const String _onboardingKey = 'onboarding_done';
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _darkModeKey = 'dark_mode';
  static const String _favouritesKey = 'favourite_products';
  static const String _cartKey = 'cart_items';

  /// Opens the local store once, at app start.
  static Future<StorageService> create() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    return StorageService._(preferences);
  }

  bool get onboardingDone => _preferences.getBool(_onboardingKey) ?? false;

  Future<void> saveProfile({required String name, required String email}) async {
    await _preferences.setBool(_onboardingKey, true);
    await _preferences.setString(_nameKey, name);
    await _preferences.setString(_emailKey, email);
  }

  String get userName => _preferences.getString(_nameKey) ?? '';
  String get userEmail => _preferences.getString(_emailKey) ?? '';

  bool get darkMode => _preferences.getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool value) => _preferences.setBool(_darkModeKey, value);

  /// Favourites are stored as JSON strings so they survive an app restart.
  List<String> get favouriteProducts =>
      _preferences.getStringList(_favouritesKey) ?? <String>[];

  Future<void> saveFavouriteProducts(List<String> value) =>
      _preferences.setStringList(_favouritesKey, value);

  /// The cart is stored the same way, as JSON strings.
  List<String> get cartItems =>
      _preferences.getStringList(_cartKey) ?? <String>[];

  Future<void> saveCartItems(List<String> value) =>
      _preferences.setStringList(_cartKey, value);
}
