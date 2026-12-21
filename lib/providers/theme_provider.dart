import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import 'prefs_provider.dart';

/// Light or dark, remembered on the device.
class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    return storage.darkMode ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    final bool darkMode = state != ThemeMode.dark;
    await ref.read(storageServiceProvider).saveDarkMode(darkMode);
    state = darkMode ? ThemeMode.dark : ThemeMode.light;
  }
}

final NotifierProvider<ThemeNotifier, ThemeMode> themeProvider =
    NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);
