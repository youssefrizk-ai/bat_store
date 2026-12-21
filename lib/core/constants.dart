/// Values that stay the same the whole time the app runs.
class AppConstants {
  const AppConstants._();

  static const String apiBaseUrl = 'https://dummyjson.com';

  /// How many products one page of the list holds.
  static const int pageSize = 4;
}

/// The clothing sections of Bat Store.
///
/// The key is the DummyJSON category slug used in the URL, the value is the
/// label shown on the chip.
const Map<String, String> clothingCategories = <String, String>{
  'mens-shirts': 'Men shirts',
  'mens-shoes': 'Men shoes',
  'womens-dresses': 'Dresses',
  'womens-shoes': 'Women shoes',
  'tops': 'Tops',
  'womens-bags': 'Bags',
};
