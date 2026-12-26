import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cross_file/cross_file.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'app_exception.dart';
import 'notification_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notifications = NotificationService();

  static const _webClientId =
      '194399373985-mhptfmnk0vsilbfq4jetusg3jc5kqlgu.apps.googleusercontent.com';

  // Web'de Firebase'in kendi penceresi kullanılır; eklenti yalnızca mobilde kurulur.
  static final GoogleSignIn _google =
      GoogleSignIn(serverClientId: _webClientId, scopes: ['email', 'profile']);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  bool get isPasswordAccount =>
      currentUser?.providerData.any((p) => p.providerId == 'password') ?? false;

  /// Doğrulanmamış hesaplar 5 gün kullanılabilir, sonra doğrulama zorunludur.
  bool get mustVerifyEmail {
    final user = currentUser;
    if (user == null || user.emailVerified || !isPasswordAccount) return false;
    final created = user.metadata.creationTime;
    return created != null && DateTime.now().difference(created).inDays >= 5;
  }

  String get _uid {
    final uid = currentUser?.uid;
    if (uid == null) {
      throw const AppException('Önce giriş yap.', 'Please sign in first.');
    }
    return uid;
  }

  // ---------------------------------------------------------------- Oturum

  Exception _authError(Object e) {
    if (e is AppException || e is CancelledException) return e as Exception;
    final code = e is FirebaseAuthException ? e.code : e.toString();
    bool has(String s) => code.contains(s);
    if (has('popup-closed') || has('cancelled') || has('canceled')) {
      return const CancelledException();
    }
    if (has('user-not-found') ||
        has('wrong-password') ||
        has('invalid-credential') ||
        has('INVALID_LOGIN_CREDENTIALS')) {
      return const AppException(
          'E-posta veya şifre hatalı.', 'The email or password is incorrect.');
    }
    if (has('email-already-in-use')) {
      return const AppException(
          'Bu e-posta ile zaten bir hesap var. Giriş yapmayı dene.',
          'An account already uses this email. Try signing in.');
    }
    if (has('weak-password')) {
      return const AppException('Şifre çok zayıf. Daha uzun bir şifre seç.',
          'That password is too weak. Choose a longer one.');
    }
    if (has('invalid-email')) {
      return const AppException(
          'Geçerli bir e-posta adresi gir.', 'Enter a valid email address.');
    }
    if (has('user-disabled')) {
      return const AppException(
          'Bu hesap devre dışı bırakılmış.', 'This account is disabled.');
    }
    if (has('too-many-requests')) {
      return const AppException(
          'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
          'Too many attempts. Wait a little and try again.');
    }
    if (has('account-exists-with-different-credential')) {
      return const AppException(
          'Bu e-posta başka bir giriş yöntemiyle kayıtlı.',
          'This email is registered with a different sign-in method.');
    }
    if (has('popup-blocked')) {
      return const AppException(
          'Tarayıcı giriş penceresini engelledi. İzin verip tekrar dene.',
          'Your browser blocked the sign-in window. Allow it and try again.');
    }
    if (has('operation-not-allowed')) {
      return const AppException('Bu giriş yöntemi şu anda kapalı.',
          'This sign-in method is currently turned off.');
    }
    if (has('requires-recent-login')) {
      return const AppException(
          'Güvenlik için çıkış yapıp yeniden giriş yap, sonra tekrar dene.',
          'For security, sign out and back in, then try again.');
    }
    if (has('network')) {
      return const AppException(
          'İnternet bağlantını kontrol et.', 'Check your internet connection.');
    }
    debugPrint('Auth error: $e');
    return const AppException('İşlem tamamlanamadı. Tekrar dene.',
        "That didn't go through. Please try again.");
  }

  Future<UserCredential> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      return result;
    } catch (e) {
      throw _authError(e);
    }
  }

  Future<UserCredential> registerWithEmailAndPassword(
    String email,
    String password,
    String displayName, {
    String accountType = 'personal',
    Map<String, dynamic> business = const {},
    String language = 'tr',
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      final user = result.user!;
      final now = DateTime.now();
      await _users.doc(user.uid).set(UserModel(
            id: user.uid,
            email: email.trim(),
            displayName: displayName,
            createdAt: now,
            lastSeen: now,
            language: language,
            accountType: accountType,
            business: business,
          ).toMap());
      // Bunlar başarısız olsa da hesap kullanılabilir; kaydı bozmasınlar.
      try {
        await user.updateDisplayName(displayName);
        await _auth.setLanguageCode(language);
        await user.sendEmailVerification();
      } catch (e) {
        debugPrint('Post-registration step failed: $e');
      }
      return result;
    } catch (e) {
      throw _authError(e);
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        await _auth.signInWithPopup(GoogleAuthProvider());
      } else {
        await _google.signOut();
        final account = await _google.signIn();
        if (account == null) throw const CancelledException();
        final tokens = await account.authentication;
        await _auth.signInWithCredential(GoogleAuthProvider.credential(
            accessToken: tokens.accessToken, idToken: tokens.idToken));
      }
      await ensureUserDocument();
    } catch (e) {
      throw _authError(e);
    }
  }

  Future<void> signInWithApple() async {
    try {
      final apple = await SignInWithApple.getAppleIDCredential(scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ]);
      await _auth.signInWithCredential(OAuthProvider('apple.com').credential(
          idToken: apple.identityToken, accessToken: apple.authorizationCode));
      // Apple adı yalnızca ilk girişte verir.
      final name =
          [apple.givenName, apple.familyName].whereType<String>().join(' ');
      await ensureUserDocument(name: name.trim().isEmpty ? null : name.trim());
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const CancelledException();
      }
      throw const AppException('Apple ile giriş yapılamadı. Tekrar dene.',
          "Couldn't sign in with Apple. Please try again.");
    } catch (e) {
      throw _authError(e);
    }
  }

  /// Oturum açık ama profil belgesi yoksa oluşturur (sosyal giriş, yarım kayıt).
  /// Kullanıcı hesap türünü daha sonra seçer.
  Future<void> ensureUserDocument({String? name}) async {
    final user = currentUser;
    if (user == null) return;
    final doc = await _users.doc(user.uid).get();
    if (doc.exists) return;
    final now = DateTime.now();
    await _users.doc(user.uid).set(UserModel(
          id: user.uid,
          email: user.email ?? '',
          displayName: name ?? user.displayName ?? '',
          photoURL: user.photoURL,
          createdAt: now,
          lastSeen: now,
          emailVerified: user.emailVerified,
          onboarded: false,
        ).toMap());
  }

  Future<void> completeAccountSetup({
    required String displayName,
    required String accountType,
    Map<String, dynamic> business = const {},
  }) async {
    await _users.doc(_uid).update({
      'displayName': displayName,
      'accountType': accountType,
      'business': business,
      'onboarded': true,
    });
  }

  Future<void> sendEmailVerification() async {
    try {
      await currentUser?.sendEmailVerification();
    } catch (e) {
      throw _authError(e);
    }
  }

  /// Sunucudan doğrulama durumunu yeniler ve profile yansıtır.
  Future<bool> refreshEmailVerified() async {
    final user = currentUser;
    if (user == null) return false;
    try {
      await user.reload();
    } catch (e) {
      throw _authError(e);
    }
    final verified = currentUser?.emailVerified ?? false;
    if (verified) {
      await _users
          .doc(user.uid)
          .update({'emailVerified': true, 'disabled': false});
    }
    return verified;
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      // Bir e-postanın kayıtlı olup olmadığını dışarıya sızdırma.
      if (e is FirebaseAuthException && e.code == 'user-not-found') return;
      throw _authError(e);
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await _google.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  /// Önce kimliği doğrular; böylece profil silinip hesap ortada kalmaz.
  Future<void> deleteAccount(
      {String? password, Future<void> Function()? onVerified}) async {
    final user = currentUser;
    if (user == null) return;
    try {
      if (isPasswordAccount) {
        await user.reauthenticateWithCredential(EmailAuthProvider.credential(
            email: user.email!, password: password ?? ''));
      } else {
        final last = user.metadata.lastSignInTime;
        if (last == null || DateTime.now().difference(last).inMinutes >= 4) {
          throw FirebaseAuthException(code: 'requires-recent-login');
        }
      }
      await onVerified?.call();
      await _users.doc(user.uid).delete();
      await user.delete();
    } catch (e) {
      if (e is FirebaseAuthException &&
          const {
            'wrong-password',
            'invalid-credential',
            'invalid-login-credentials'
          }.contains(e.code)) {
        throw const AppException('Şifre hatalı.', 'Wrong password.');
      }
      throw _authError(e);
    }
  }

  // ---------------------------------------------------------------- Profil

  UserModel _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      UserModel.fromMap({...doc.data()!, 'id': doc.id});

  Future<UserModel?> getUserData(String userId) async {
    final doc = await _users.doc(userId).get();
    return doc.exists ? _fromDoc(doc) : null;
  }

  Future<UserModel> getUserProfile(String userId) async {
    final user = await getUserData(userId);
    if (user == null) {
      throw const AppException(
          'Bu kullanıcı artık yok.', 'This user no longer exists.');
    }
    return user;
  }

  Stream<UserModel?> streamUser(String userId) => _users
      .doc(userId)
      .snapshots()
      .map((doc) => doc.exists ? _fromDoc(doc) : null);

  Stream<UserModel?> streamCurrentUser() {
    final uid = currentUser?.uid;
    return uid == null ? Stream.value(null) : streamUser(uid);
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    await _users.doc(_uid).update(data);
    final name = data['displayName'];
    if (name is String) {
      try {
        await currentUser?.updateDisplayName(name);
      } catch (_) {}
    }
  }

  Future<void> updateAppointmentSettings(Map<String, dynamic> settings) =>
      _users.doc(_uid).update({
        for (final e in settings.entries)
          'appointmentSettings.${e.key}': e.value
      });

  Future<void> updatePrivacySettings(Map<String, dynamic> settings) =>
      _users.doc(_uid).update({
        for (final e in settings.entries) 'privacySettings.${e.key}': e.value
      });

  Future<void> updateServices(List<ServiceModel> services) => _users
      .doc(_uid)
      .update({'services': services.map((s) => s.toMap()).toList()});

  Future<void> touchLastSeen() async {
    try {
      await _users.doc(_uid).update({'lastSeen': Timestamp.now()});
    } catch (_) {}
  }

  /// Fotoğraf Firestore belgesinde base64 tutulur; belge sınırı 1 MB olduğu
  /// için küçük bir kareye indirilir.
  Future<void> updateProfilePhoto(XFile file) async {
    var bytes = await file.readAsBytes();
    if (!kIsWeb) {
      bytes = await FlutterImageCompress.compressWithList(bytes,
          minWidth: 512, minHeight: 512, quality: 82);
    }
    if (bytes.length > 600 * 1024) {
      throw const AppException('Fotoğraf çok büyük. Daha küçük bir tane seç.',
          'That photo is too large. Choose a smaller one.');
    }
    await _users
        .doc(_uid)
        .update({'photoURL': 'data:image/jpeg;base64,${base64Encode(bytes)}'});
  }

  Future<void> removeProfilePhoto() =>
      _users.doc(_uid).update({'photoURL': null});

  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _users.get();
    final users = <UserModel>[];
    for (final doc in snapshot.docs) {
      if (doc.id == currentUser?.uid) continue;
      try {
        final user = _fromDoc(doc);
        if (user.displayName.trim().isEmpty || !user.onboarded) continue;
        users.add(user);
      } catch (e) {
        // Tek bir bozuk kayıt bütün listeyi düşürmesin.
        debugPrint('Skipping malformed user ${doc.id}: $e');
      }
    }
    return users;
  }

  Future<List<UserModel>> getUsersByIds(List<String> ids) async {
    final users = await Future.wait(ids.map((id) async {
      try {
        return await getUserData(id);
      } catch (_) {
        return null;
      }
    }));
    return users.whereType<UserModel>().toList();
  }

  // ---------------------------------------------------------------- Takip

  /// Açık profili takip eder, gizli profile istek gönderir.
  Future<void> followUser(String targetId) async {
    final uid = _uid;
    final target = await getUserProfile(targetId);
    final me = await getUserProfile(uid);
    if (me.blockedUsers.contains(targetId) ||
        target.blockedUsers.contains(uid) ||
        target.privacySettings['whoCanFollow'] == 'nobody') {
      throw const AppException('Bu kullanıcı yeni takipçi kabul etmiyor.',
          "This user isn't accepting new followers.");
    }
    final request = target.isPrivateProfile;
    final batch = _firestore.batch()
      ..update(_users.doc(uid), {
        request ? 'sentFollowRequests' : 'following':
            FieldValue.arrayUnion([targetId])
      })
      ..update(_users.doc(targetId), {
        request ? 'followRequests' : 'followers': FieldValue.arrayUnion([uid])
      });
    await batch.commit();
    await _notifications.send(
      userId: targetId,
      type: request
          ? NotificationType.followRequest
          : NotificationType.newFollower,
      actorName: me.displayName,
    );
  }

  Future<void> unfollowUser(String targetId) => (_firestore.batch()
        ..update(_users.doc(_uid), {
          'following': FieldValue.arrayRemove([targetId])
        })
        ..update(_users.doc(targetId), {
          'followers': FieldValue.arrayRemove([_uid])
        }))
      .commit();

  Future<void> cancelFollowRequest(String targetId) => (_firestore.batch()
        ..update(_users.doc(_uid), {
          'sentFollowRequests': FieldValue.arrayRemove([targetId])
        })
        ..update(_users.doc(targetId), {
          'followRequests': FieldValue.arrayRemove([_uid])
        }))
      .commit();

  Future<void> acceptFollowRequest(String requesterId) async {
    final uid = _uid;
    await (_firestore.batch()
          ..update(_users.doc(uid), {
            'followRequests': FieldValue.arrayRemove([requesterId]),
            'followers': FieldValue.arrayUnion([requesterId]),
          })
          ..update(_users.doc(requesterId), {
            'sentFollowRequests': FieldValue.arrayRemove([uid]),
            'following': FieldValue.arrayUnion([uid]),
          }))
        .commit();
    final me = await getUserProfile(uid);
    await _notifications.send(
      userId: requesterId,
      type: NotificationType.followAccepted,
      actorName: me.displayName,
    );
  }

  Future<void> rejectFollowRequest(String requesterId) => (_firestore.batch()
        ..update(_users.doc(_uid), {
          'followRequests': FieldValue.arrayRemove([requesterId])
        })
        ..update(_users.doc(requesterId), {
          'sentFollowRequests': FieldValue.arrayRemove([_uid])
        }))
      .commit();

  // ---------------------------------------------------------------- Güvenlik

  Future<void> blockUser(String targetId) async {
    final uid = _uid;
    // Kurallar karşı tarafta bu iki alan grubunun ayrı ayrı yazılmasını istiyor.
    await _users.doc(uid).update({
      'blockedUsers': FieldValue.arrayUnion([targetId]),
      for (final f in [
        'followers',
        'following',
        'followRequests',
        'sentFollowRequests'
      ])
        f: FieldValue.arrayRemove([targetId]),
    });
    await _users.doc(targetId).update({
      'followers': FieldValue.arrayRemove([uid]),
      'followRequests': FieldValue.arrayRemove([uid]),
    });
    await _users.doc(targetId).update({
      'following': FieldValue.arrayRemove([uid]),
      'sentFollowRequests': FieldValue.arrayRemove([uid]),
    });
  }

  Future<void> unblockUser(String targetId) => _users.doc(_uid).update({
        'blockedUsers': FieldValue.arrayRemove([targetId])
      });

  Future<void> reportUser(String userId, String reason, String description) =>
      _firestore.collection('reports').add({
        'reporterId': _uid,
        'reportedUserId': userId,
        'reason': reason,
        'description': description,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
}
