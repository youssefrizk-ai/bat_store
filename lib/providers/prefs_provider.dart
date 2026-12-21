import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';

/// Holds the one [StorageService] created in main() after shared_preferences
/// has opened. Every provider that needs the disk reads it from here.
final Provider<StorageService> storageServiceProvider =
    Provider<StorageService>((Ref<StorageService> ref) {
  throw UnimplementedError('storageServiceProvider is overridden in main()');
});
