import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthState extends ChangeNotifier {
  AuthState({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance {
    _googleInit = GoogleSignIn.instance.initialize(
      clientId: _googleClientId,
      serverClientId: _googleServerClientId,
    );
    _authSub = _firebaseAuth.authStateChanges().listen(
      (_) => notifyListeners(),
    );
  }

  static const _googleServerClientId =
      '465241440380-gkrr41uc89b8nec3el2alh5rg826ji1g.apps.googleusercontent.com';

  static String? get _googleClientId {
    if (kIsWeb) return _googleServerClientId;
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
        return _googleServerClientId;
      default:
        return null;
    }
  }

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  late final Future<void> _googleInit;
  late final StreamSubscription<User?> _authSub;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  User? get user => _firebaseAuth.currentUser;

  void setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  Future<void> signIn({
    required String identifier,
    required String password,
  }) async {
    setLoading(true);
    try {
      final email = identifier.contains('@')
          ? identifier.trim()
          : await _emailForPhone(identifier);
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } finally {
      setLoading(false);
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
    required String phone,
  }) async {
    setLoading(true);
    try {
      final normalizedPhone = _normalizePhone(phone);
      final existingPhone = await _firestore
          .collection('phone_logins')
          .doc(normalizedPhone)
          .get();
      if (existingPhone.exists) {
        throw FirebaseAuthException(
          code: 'phone-already-in-use',
          message: 'An account already exists for this phone number.',
        );
      }
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final name = displayName.trim();
      if (name.isNotEmpty) {
        await credential.user?.updateDisplayName(name);
      }
      final user = credential.user;
      if (user != null) {
        await _saveUserProfile(user.uid, {
          'uid': user.uid,
          'name': name,
          'email': email.trim(),
          'phone': normalizedPhone,
          'college': '',
          'score': 0,
          'rank': 0,
          'skills': [],
          'createdAt': FieldValue.serverTimestamp(),
        });
        await _savePhoneLogin(
          phone: normalizedPhone,
          email: email.trim(),
          uid: user.uid,
        );
      }
    } finally {
      setLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    setLoading(true);
    try {
      await _googleInit;
      final lightweightSignIn = GoogleSignIn.instance
          .attemptLightweightAuthentication();
      final googleUser =
          await lightweightSignIn ??
          (GoogleSignIn.instance.supportsAuthenticate()
              ? await GoogleSignIn.instance.authenticate()
              : throw const GoogleSignInException(
                  code: GoogleSignInExceptionCode.uiUnavailable,
                  description:
                      'Google interactive sign-in is unavailable on this platform.',
                ));
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw FirebaseAuthException(
          code: 'missing-google-token',
          message: 'Google did not return an ID token.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      await _saveSignedInGoogleUser(
        userCredential.user,
        displayName: googleUser.displayName,
        email: googleUser.email,
        photoUrl: googleUser.photoUrl,
      );
    } finally {
      setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _googleInit;
    try {
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException {
      // Credential Manager cleanup can fail on some emulator/device builds.
      // Firebase sign-out below is the important session boundary.
    }
    await _firebaseAuth.signOut();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _readUserProfile(
    String uid,
  ) async {
    try {
      return _firestore.collection('users').doc(uid).get();
    } on FirebaseException {
      return null;
    }
  }

  Future<void> _saveUserProfile(String uid, Map<String, Object?> data) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .set(data, SetOptions(merge: true));
      await _savePublicProfile(uid, data);
    } on FirebaseException {
      // Authentication is the source of truth for account creation. If profile
      // persistence is blocked by Firestore rules, keep the user signed in.
    }
  }

  Future<void> _savePhoneLogin({
    required String phone,
    required String email,
    required String uid,
  }) {
    return _firestore.collection('phone_logins').doc(phone).set({
      'uid': uid,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> _emailForPhone(String phone) async {
    final normalizedPhone = _normalizePhone(phone);
    final snapshot = await _firestore
        .collection('phone_logins')
        .doc(normalizedPhone)
        .get();
    final email = snapshot.data()?['email'] as String?;
    if (!snapshot.exists || email == null || email.isEmpty) {
      throw FirebaseAuthException(
        code: 'phone-not-found',
        message: 'No account was found for this phone number.',
      );
    }
    return email;
  }

  String _normalizePhone(String phone) => phone.replaceAll(RegExp(r'\D'), '');

  Future<void> _savePublicProfile(String uid, Map<String, Object?> data) {
    return _firestore.collection('public_profiles').doc(uid).set({
      'uid': uid,
      'name': data['name'] ?? '',
      'photoUrl': data['photoUrl'] ?? '',
      'score': data['score'] ?? 0,
      'rank': data['rank'] ?? 0,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _saveSignedInGoogleUser(
    User? user, {
    String? displayName,
    String? email,
    String? photoUrl,
  }) async {
    if (user == null) return;
    final existing = await _readUserProfile(user.uid);
    await _saveUserProfile(user.uid, {
      'uid': user.uid,
      'name': user.displayName ?? displayName ?? '',
      'email': user.email ?? email ?? '',
      'photoUrl': user.photoURL ?? photoUrl,
      'college': '',
      if (existing == null || !existing.exists) 'score': 0,
      if (existing == null || !existing.exists) 'rank': 0,
      if (existing == null || !existing.exists) 'skills': [],
      if (existing == null || !existing.exists)
        'createdAt': FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }
}
