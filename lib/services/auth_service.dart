import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../l10n/language.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}

/// Kullanıcıya olduğu gibi gösterilebilecek hata.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

abstract class AuthService {
  Stream<AppUser?> get userChanges;
  AppUser? get currentUser;
  Future<void> signIn(String email, String password);
  Future<void> register(String name, String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> updateName(String name);
  Future<void> signOut();
}

String authErrorMessage(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'INVALID_LOGIN_CREDENTIALS' => 'E-posta veya şifre yanlış.'.tr,
  'email-already-in-use' =>
    'Bu e-posta ile zaten bir hesap var. Giriş yapmayı dene.'.tr,
  'weak-password' => 'Bu şifre çok zayıf. En az 6 karakter kullan.'.tr,
  'invalid-email' => 'E-posta adresi geçerli görünmüyor.'.tr,
  'user-disabled' => 'Bu hesap kapatılmış.'.tr,
  'too-many-requests' =>
    'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.'.tr,
  'network-request-failed' =>
    'İnternete bağlanılamadı. Bağlantını kontrol et.'.tr,
  'account-exists-with-different-credential' =>
    'Bu e-posta başka bir giriş yöntemiyle kayıtlı.'.tr,
  _ => '${'Bir şeyler ters gitti. Tekrar dene.'.tr} ($code)',
};

class FirebaseAuthService implements AuthService {
  final _auth = FirebaseAuth.instance;

  AppUser? _toUser(User? user) => user == null
      ? null
      : AppUser(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
          photoUrl: user.photoURL,
        );

  @override
  Stream<AppUser?> get userChanges => _auth.userChanges().map(_toUser);

  @override
  AppUser? get currentUser => _toUser(_auth.currentUser);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(authErrorMessage(e.code));
    }
  }

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> register(String name, String email, String password) =>
      _guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await result.user!.updateDisplayName(name);
        _saveProfile();
      });

  /// Profil kaydı uygulamanın çalışması için şart değil; hata girişi engellemez.
  void _saveProfile() {
    final user = _auth.currentUser!;
    FirebaseFirestore.instance
        .collection('Person')
        .doc(user.uid)
        .set({
          'userName': user.displayName ?? '',
          'email': user.email ?? '',
        }, SetOptions(merge: true))
        .catchError((Object e) => debugPrint('Profil kaydedilemedi: $e'));
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> updateName(String name) => _guard(() async {
    await _auth.currentUser!.updateDisplayName(name);
    _saveProfile();
  });

  @override
  Future<void> signOut() => _auth.signOut();
}
