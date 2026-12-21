import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';

/// Provided once in main() after shared_preferences has opened.
final Provider<StorageService> storageServiceProvider =
    Provider<StorageService>((Ref<StorageService> ref) {
  throw UnimplementedError('storageServiceProvider is overridden in main()');
});

/// Everything the app remembers about the user.
@immutable
class Settings {
  const Settings({
    required this.onboardingDone,
    required this.name,
    required this.email,
    required this.darkMode,
  });

  final bool onboardingDone;
  final String name;
  final String email;
  final bool darkMode;

  Settings copyWith({
    bool? onboardingDone,
    String? name,
    String? email,
    bool? darkMode,
  }) {
    return Settings(
      onboardingDone: onboardingDone ?? this.onboardingDone,
      name: name ?? this.name,
      email: email ?? this.email,
      darkMode: darkMode ?? this.darkMode,
    );
  }
}

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    return Settings(
      onboardingDone: storage.onboardingDone,
      name: storage.userName,
      email: storage.userEmail,
      darkMode: storage.darkMode,
    );
  }

  /// Called by the onboarding form. The router guard reads this flag.
  Future<void> completeOnboarding({
    required String name,
    required String email,
  }) async {
    await ref
        .read(storageServiceProvider)
        .saveProfile(name: name, email: email);
    state = state.copyWith(onboardingDone: true, name: name, email: email);
  }

  Future<void> toggleDarkMode() async {
    final bool darkMode = !state.darkMode;
    await ref.read(storageServiceProvider).saveDarkMode(darkMode);
    state = state.copyWith(darkMode: darkMode);
  }
}

final NotifierProvider<SettingsNotifier, Settings> settingsProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
