import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';

import '../models/user_model.dart';
import '../models/category_model.dart';
import 'firestore_service.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    FlutterSecureStorage? secureStorage,
    FirestoreService? firestoreService,
    LocalAuthentication? localAuth,
  })  : _auth           = auth           ?? FirebaseAuth.instance,
        _googleSignIn   = googleSignIn   ?? GoogleSignIn(),
        _secureStorage  = secureStorage  ?? const FlutterSecureStorage(),
        _firestoreService = firestoreService ?? FirestoreService(),
        _localAuth      = localAuth      ?? LocalAuthentication();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FlutterSecureStorage _secureStorage;
  final FirestoreService _firestoreService;
  final LocalAuthentication _localAuth;

  static const _tokenKey = 'auth_token';

  // ── Stream ──────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ── Sign In with Google ────────────────────────────
  Future<UserModel?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken:     googleAuth.idToken,
    );

    final userCred = await _auth.signInWithCredential(credential);
    return _handleUserCredential(userCred);
  }

  // ── Email / Password ───────────────────────────────
  Future<UserModel?> signInWithEmail(String email, String password) async {
    final userCred = await _auth.signInWithEmailAndPassword(
      email: email, password: password,
    );
    return _handleUserCredential(userCred);
  }

  Future<UserModel?> registerWithEmail(
    String email, String password, String displayName,
  ) async {
    final userCred = await _auth.createUserWithEmailAndPassword(
      email: email, password: password,
    );
    await userCred.user?.updateDisplayName(displayName);
    await userCred.user?.reload();
    return _handleUserCredential(userCred, displayName: displayName);
  }

  // ── Biometric Auth ──────────────────────────────────
  Future<bool> canUseBiometrics() async {
    final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
    final bool canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
    return canAuthenticate;
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      final bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access UniVault',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      return authenticated;
    } catch (e) {
      return false;
    }
  }

  // ── Token ──────────────────────────────────────────
  Future<void> _saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  Future<String?> getSavedToken() async {
    return _secureStorage.read(key: _tokenKey);
  }

  Future<String?> refreshToken() async {
    final token = await _auth.currentUser?.getIdToken(true);
    if (token != null) await _saveToken(token);
    return token;
  }

  // ── Sign Out ───────────────────────────────────────
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
      _secureStorage.delete(key: _tokenKey),
    ]);
  }

  // ── Password Reset ─────────────────────────────────
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ── Internal ───────────────────────────────────────
  Future<UserModel?> _handleUserCredential(
    UserCredential cred, {String? displayName}
  ) async {
    final user = cred.user;
    if (user == null) return null;

    final token = await user.getIdToken();
    if (token != null) await _saveToken(token);

    final userModel = UserModel(
      uid:         user.uid,
      email:       user.email ?? '',
      displayName: displayName ?? user.displayName ?? user.email?.split('@')[0] ?? 'User',
      photoUrl:    user.photoURL,
      createdAt:   DateTime.now(),
      lastLogin:   DateTime.now(),
    );

    final exists = await _firestoreService.userExists(user.uid);
    if (!exists) {
      await _firestoreService.createUser(userModel);
      await _seedDefaultCategories(user.uid);
    } else {
      await _firestoreService.updateLastLogin(user.uid);
    }

    return userModel;
  }

  Future<void> _seedDefaultCategories(String uid) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final cat in defaultCategories) {
      final ref = FirebaseFirestore.instance
          .collection('categories')
          .doc(uid)
          .collection('items')
          .doc();
      batch.set(ref, {
        ...cat,
        'userId':    uid,
        'isDefault': true,
        'createdAt': Timestamp.now(),
      });
    }
    await batch.commit();
  }

  // ── Update Display Name ────────────────────────────
  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.updateDisplayName(uid, name);
    }
  }
}
