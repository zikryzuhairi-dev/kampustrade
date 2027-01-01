import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _currentUser;
  bool _isLoading = false;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;

  AuthProvider() {
    _authSub = _auth.authStateChanges().listen((firebaseUser) {
      if (firebaseUser == null) {
        _userSub?.cancel();
        _userSub = null;
        if (_currentUser != null) {
          _currentUser = null;
          notifyListeners();
        }
      } else if (_currentUser?.uid != firebaseUser.uid) {
        _startUserProfileListener(firebaseUser.uid);
      }
    });
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _auth.currentUser != null;
  String? get currentUid => _currentUser?.uid ?? _auth.currentUser?.uid;
  bool get isEmailVerified =>
      (_auth.currentUser?.emailVerified ?? false) ||
      (_currentUser?.isEmailVerified ?? false);

  bool isListingSaved(String listingId) {
    return _currentUser?.savedListingIds.contains(listingId) ?? false;
  }

  bool isUserBlocked(String uid) {
    if (uid.isEmpty) return false;
    return _currentUser?.blockedUserIds.contains(uid) ?? false;
  }

  // AI-assisted: Gemini & Google Antigravity, see AI Log #3 & #6
  Future<void> initAuth() async {
    final user = _auth.currentUser;
    if (user == null) {
      _currentUser = null;
      notifyListeners();
      return;
    }

    try {
      await user.reload();
      final refreshed = _auth.currentUser ?? user;
      final verified = refreshed.emailVerified;
      if (verified) {
        await refreshed.getIdToken(true);
      }

      final doc = await _firestore.collection('users').doc(refreshed.uid).get();
      if (doc.exists && doc.data() != null) {
        final loaded = UserModel.fromMap(doc.data()!, doc.id);
        _currentUser = loaded.copyWith(isEmailVerified: verified || loaded.isEmailVerified);
        if (verified && !loaded.isEmailVerified) {
          await _firestore
              .collection('users')
              .doc(refreshed.uid)
              .set({'isEmailVerified': true}, SetOptions(merge: true));
        }
      } else {
        final rawName = refreshed.displayName?.trim() ?? '';
        final fallback = UserModel(
          uid: refreshed.uid,
          fullName: rawName.isNotEmpty ? rawName : 'Verified Student',
          email: refreshed.email ?? '',
          matricId: 'S7XXXX',
          phone: '',
          isEmailVerified: verified,
        );
        await _firestore
            .collection('users')
            .doc(refreshed.uid)
            .set(fallback.toMap(), SetOptions(merge: true));
        _currentUser = fallback;
      }
      _startUserProfileListener(refreshed.uid);
      notifyListeners();
    } catch (e) {
      debugPrint('initAuth error: $e');
    }
  }

  void _startUserProfileListener(String uid) {
    _userSub?.cancel();
    _userSub = _firestore.collection('users').doc(uid).snapshots().listen(
      (doc) {
        if (doc.exists && doc.data() != null) {
          final loaded = UserModel.fromMap(doc.data()!, doc.id);
          final authVerified = _auth.currentUser?.emailVerified ?? false;
          _currentUser = loaded.copyWith(
            isEmailVerified: authVerified || loaded.isEmailVerified,
          );
          notifyListeners();
        }
      },
      onError: (Object error) {
        debugPrint('User profile listener error: $error');
      },
    );
  }

  Future<UserModel?> getUserById(String uid) async {
    if (uid.isEmpty) return null;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      debugPrint('getUserById error: $e');
    }
    return null;
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String matricId,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = cred.user!.uid;
      await cred.user!.updateDisplayName(fullName.trim());

      final newUser = UserModel(
        uid: uid,
        fullName: fullName.trim(),
        email: email.trim().toLowerCase(),
        matricId: matricId.trim().toUpperCase(),
        phone: phone.trim(),
        isEmailVerified: false,
      );

      await _firestore.collection('users').doc(uid).set(newUser.toMap());

      try {
        await cred.user!.sendEmailVerification();
      } catch (e) {
        debugPrint('sendEmailVerification error: $e');
      }

      _currentUser = newUser;
      _startUserProfileListener(uid);
    } on FirebaseAuthException catch (e) {
      throw _friendlyAuthError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await cred.user?.reload();
      final user = _auth.currentUser ?? cred.user!;
      final uid = user.uid;
      final verified = user.emailVerified;
      if (verified) {
        await user.getIdToken(true);
      }

      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final loaded = UserModel.fromMap(doc.data()!, doc.id);
        _currentUser =
            loaded.copyWith(isEmailVerified: verified || loaded.isEmailVerified);
        if (verified && !loaded.isEmailVerified) {
          await _firestore
              .collection('users')
              .doc(uid)
              .set({'isEmailVerified': true}, SetOptions(merge: true));
        }
      } else {
        final rawName = user.displayName?.trim() ?? '';
        _currentUser = UserModel(
          uid: uid,
          fullName: rawName.isNotEmpty ? rawName : 'Verified Student',
          email: user.email ?? email.trim(),
          matricId: 'S7XXXX',
          phone: '',
          isEmailVerified: verified,
        );
        await _firestore
            .collection('users')
            .doc(uid)
            .set(_currentUser!.toMap(), SetOptions(merge: true));
      }
      _startUserProfileListener(uid);
    } on FirebaseAuthException catch (e) {
      throw _friendlyAuthError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _friendlyAuthError(e);
    }
  }

  // AI-assisted: Google Antigravity, see AI Log #6
  Future<bool> reloadEmailVerificationStatus() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final refreshed = _auth.currentUser;
    final verified = refreshed?.emailVerified ?? false;
    if (verified && refreshed != null) {
      await refreshed.getIdToken(true);
      await _firestore
          .collection('users')
          .doc(refreshed.uid)
          .set({'isEmailVerified': true}, SetOptions(merge: true));
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(isEmailVerified: true);
      }
      notifyListeners();
    }
    return verified;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _friendlyAuthError(e);
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String matricId,
    required String phone,
  }) async {
    final uid = currentUid;
    if (uid == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _firestore.collection('users').doc(uid).set(
        {
          'fullName': fullName.trim(),
          'matricId': matricId.trim().toUpperCase(),
          'campusId': matricId.trim().toUpperCase(),
          'phone': phone.trim(),
        },
        SetOptions(merge: true),
      );
      await _auth.currentUser?.updateDisplayName(fullName.trim());
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(
          fullName: fullName.trim(),
          matricId: matricId.trim().toUpperCase(),
          phone: phone.trim(),
        );
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfilePhoto(String photoDataUri) async {
    final uid = currentUid;
    if (uid == null) return;

    await _firestore.collection('users').doc(uid).set(
      {'photoBase64': photoDataUri},
      SetOptions(merge: true),
    );
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(photoBase64: photoDataUri);
      notifyListeners();
    }
  }

  Future<void> toggleSavedListing(String listingId) async {
    final uid = currentUid;
    if (uid == null) return;

    final alreadySaved = isListingSaved(listingId);
    final updatedIds = List<String>.from(_currentUser?.savedListingIds ?? []);
    if (alreadySaved) {
      updatedIds.remove(listingId);
    } else {
      updatedIds.add(listingId);
    }

    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(savedListingIds: updatedIds);
      notifyListeners();
    }

    await _firestore.collection('users').doc(uid).set(
      {
        'savedListingIds': alreadySaved
            ? FieldValue.arrayRemove([listingId])
            : FieldValue.arrayUnion([listingId]),
      },
      SetOptions(merge: true),
    );
  }

  // AI-assisted: Google Antigravity, see AI Log #6
  Future<void> blockUser(String targetUid) async {
    final uid = currentUid;
    if (uid == null || targetUid.isEmpty || targetUid == uid) return;

    final updated = List<String>.from(_currentUser?.blockedUserIds ?? []);
    if (!updated.contains(targetUid)) {
      updated.add(targetUid);
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(blockedUserIds: updated);
        notifyListeners();
      }
    }

    await _firestore.collection('users').doc(uid).set(
      {'blockedUserIds': FieldValue.arrayUnion([targetUid])},
      SetOptions(merge: true),
    );
  }

  Future<void> unblockUser(String targetUid) async {
    final uid = currentUid;
    if (uid == null || targetUid.isEmpty) return;

    final updated = List<String>.from(_currentUser?.blockedUserIds ?? []);
    updated.remove(targetUid);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(blockedUserIds: updated);
      notifyListeners();
    }

    await _firestore.collection('users').doc(uid).set(
      {'blockedUserIds': FieldValue.arrayRemove([targetUid])},
      SetOptions(merge: true),
    );
  }

  Future<void> logout() async {
    await _userSub?.cancel();
    _userSub = null;
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'This campus email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication error (${e.code}).';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
