import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import 'prefs_provider.dart';

/// Who is using the app and whether the onboarding form is done.
@immutable
class AuthState {
  const AuthState({
    required this.onboardingDone,
    required this.name,
    required this.email,
  });

  final bool onboardingDone;
  final String name;
  final String email;

  AuthState copyWith({
    bool? onboardingDone,
    String? name,
    String? email,
  }) {
    return AuthState(
      onboardingDone: onboardingDone ?? this.onboardingDone,
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final StorageService storage = ref.watch(storageServiceProvider);
    return AuthState(
      onboardingDone: storage.onboardingDone,
      name: storage.userName,
      email: storage.userEmail,
    );
  }

  /// Called by the login form. The router guard reads this flag.
  Future<void> completeOnboarding({
    required String name,
    required String email,
  }) async {
    await ref
        .read(storageServiceProvider)
        .saveProfile(name: name, email: email);
    state = state.copyWith(onboardingDone: true, name: name, email: email);
  }
}

final NotifierProvider<AuthNotifier, AuthState> authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
