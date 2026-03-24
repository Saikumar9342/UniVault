import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

// ── Service Providers ──────────────────────────────────
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(firestoreService: ref.watch(firestoreServiceProvider));
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

// ── Auth State ─────────────────────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ── Current User Model ─────────────────────────────────
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      // Update FCM token
      NotificationService.getToken().then((token) {
        if (token != null) {
          ref.read(firestoreServiceProvider).updateFcmToken(user.uid, token);
        }
      });
      return ref.read(firestoreServiceProvider).userStream(user.uid);
    },
    loading: () => Stream.value(null),
    error:   (_, __) => Stream.value(null),
  );
});

// ── Auth Notifier ──────────────────────────────────────
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier(this._authService) : super(const AsyncValue.data(null));

  final AuthService _authService;

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _authService.signInWithGoogle());
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authService.signInWithEmail(email, password),
    );
  }

  Future<void> registerWithEmail(
    String email, String password, String name,
  ) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authService.registerWithEmail(email, password, name),
    );
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _authService.signOut());
  }

  Future<void> sendPasswordReset(String email) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authService.sendPasswordReset(email),
    );
  }

  Future<void> updateDisplayName(String name) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _authService.updateDisplayName(name),
    );
  }

  Future<bool> canUseBiometrics() => _authService.canUseBiometrics();

  Future<bool> authenticateWithBiometrics() async {
    state = const AsyncValue.loading();
    final result = await _authService.authenticateWithBiometrics();
    if (result) {
      state = const AsyncValue.data(null);
    } else {
      state = AsyncValue.error('Authentication failed', StackTrace.current);
    }
    return result;
  }

  // Convenience getters for UI
  bool get isLoading => state.isLoading;
  Object? get error   => state.hasError ? state.error : null;
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
