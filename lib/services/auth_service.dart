import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../models/user_model.dart';
// import '../services/notification_service.dart'; // Circular dependency removed
import 'package:flutter/foundation.dart' show kIsWeb;
// import 'dart:io'; // Removed to fix web build
import 'package:cross_file/cross_file.dart'; // For XFile
import 'dart:convert';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:io' if (dart.library.html) 'dart:html' as io; // Conditional import for File access if really needed, but we try XFile

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final NotificationService _notificationService = NotificationService(); // Circular dependency removed
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb
        ? '194399373985-mhptfmnk0vsilbfq4jetusg3jc5kqlgu.apps.googleusercontent.com' // Web client ID
        : null, // Mobile will use default configuration
    serverClientId: kIsWeb
        ? null // Web doesn't support serverClientId
        : '194399373985-mhptfmnk0vsilbfq4jetusg3jc5kqlgu.apps.googleusercontent.com', // Required for Android/iOS
    scopes: [
      'email',
      'profile',
    ],
  );

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last seen
      if (result.user != null) {
        await _updateLastSeen(result.user!.uid);
      }

      return result;
    } catch (e) {
      String errorMessage = 'Giriş başarısız';

      if (e.toString().contains('user-not-found')) {
        errorMessage = 'Bu email adresi ile kayıtlı kullanıcı bulunamadı.';
      } else if (e.toString().contains('wrong-password')) {
        errorMessage = 'Şifre yanlış. Lütfen tekrar deneyin.';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'Geçersiz email adresi.';
      } else if (e.toString().contains('user-disabled')) {
        errorMessage = 'Bu hesap devre dışı bırakılmış.';
      } else if (e.toString().contains('too-many-requests')) {
        errorMessage =
            'Çok fazla başarısız deneme. Lütfen daha sonra tekrar deneyin.';
      } else if (e.toString().contains('network')) {
        errorMessage =
            'İnternet bağlantısı sorunu. Lütfen bağlantınızı kontrol edin.';
      }

      throw Exception(errorMessage);
    }
  }

  // Register with email and password
  Future<UserCredential> registerWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user != null) {
        // Update display name
        await result.user!.updateDisplayName(displayName);

        // Send email verification
        await result.user!.sendEmailVerification();

        // Create user document in Firestore
        UserModel userModel = UserModel(
          id: result.user!.uid,
          email: email,
          displayName: displayName,
          createdAt: DateTime.now(),
          lastSeen: DateTime.now(),
          emailVerified: false,
        );

        await _firestore
            .collection('users')
            .doc(result.user!.uid)
            .set(userModel.toMap());
      }

      return result;
    } catch (e) {
      String errorMessage = 'Kayıt başarısız';

      if (e.toString().contains('email-already-in-use')) {
        errorMessage = 'Bu email adresi zaten kullanımda.';
      } else if (e.toString().contains('weak-password')) {
        errorMessage = 'Şifre çok zayıf. En az 6 karakter kullanın.';
      } else if (e.toString().contains('invalid-email')) {
        errorMessage = 'Geçersiz email adresi.';
      } else if (e.toString().contains('operation-not-allowed')) {
        errorMessage = 'Email/şifre ile kayıt etkinleştirilmemiş.';
      } else if (e.toString().contains('network')) {
        errorMessage =
            'İnternet bağlantısı sorunu. Lütfen bağlantınızı kontrol edin.';
      }

      throw Exception(errorMessage);
    }
  }

  // Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      print('🔵 Starting Google Sign-In...');
      // Sign out first to clear any existing session
      await _googleSignIn.signOut();
      print('🔵 Cleared previous session');

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      print('🔵 Google user: ${googleUser?.email}');

      if (googleUser == null) {
        throw Exception('Google girişi iptal edildi');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      print('🔵 Got authentication tokens');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      UserCredential result = await _auth.signInWithCredential(credential);

      if (result.user != null) {
        // Check if user exists in Firestore
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(result.user!.uid).get();

        if (!userDoc.exists) {
          // Create new user document for Google sign-in
          UserModel userModel = UserModel(
            id: result.user!.uid,
            email: result.user!.email!,
            displayName: result.user!.displayName ?? 'Kullanıcı',
            photoURL: result.user!.photoURL,
            createdAt: DateTime.now(),
            lastSeen: DateTime.now(),
            emailVerified: result.user!.emailVerified,
          );

          await _firestore
              .collection('users')
              .doc(result.user!.uid)
              .set(userModel.toMap());
        } else {
          // Update last seen for existing user
          await _updateLastSeen(result.user!.uid);
        }
      }

      return result;
    } catch (e) {
      print('❌ Google Sign-In Error: $e');
      print('❌ Error Type: ${e.runtimeType}');
      String errorMessage = 'Google girişi başarısız';

      if (e.toString().contains('invalid-credential')) {
        errorMessage =
            'Google hesap bilgileri geçersiz. Lütfen tekrar deneyin.';
      } else if (e.toString().contains('network')) {
        errorMessage =
            'İnternet bağlantısı sorunu. Lütfen bağlantınızı kontrol edin.';
      } else if (e.toString().contains('popup')) {
        errorMessage = 'Popup engellendi. Lütfen popup engelleyiciyi kapatın.';
      } else if (e.toString().contains('403') ||
          e.toString().contains('PERMISSION_DENIED')) {
        errorMessage =
            'Google API erişimi reddedildi. Lütfen daha sonra tekrar deneyin.';
      } else if (e.toString().contains('People API')) {
        errorMessage =
            'Google People API etkinleştirilmeli. Lütfen daha sonra tekrar deneyin.';
      } else if (e.toString().contains('OAuth')) {
        errorMessage =
            'Google OAuth yapılandırması eksik. Lütfen daha sonra tekrar deneyin.';
      } else if (e.toString().contains('cancelled')) {
        errorMessage = 'Google girişi iptal edildi.';
      } else if (e.toString().contains('Future already completed')) {
        errorMessage =
            'Google girişi zaten tamamlandı. Lütfen sayfayı yenileyin.';
      }

      throw Exception(errorMessage);
    }
  }

  // Sign in with Apple
  Future<UserCredential> signInWithApple() async {
    try {
      print('🔴 Starting Apple Sign-In...');
      
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthProvider = OAuthProvider('apple.com');
      final credential = oauthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      // Sign in to Firebase with the credential
      UserCredential result = await _auth.signInWithCredential(credential);

      if (result.user != null) {
        // Check if user exists in Firestore
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(result.user!.uid).get();

        if (!userDoc.exists) {
          // Create new user document for Apple sign-in
          // Apple only provides name on first sign in, so we should check result.user.displayName 
          // or construct it from appleCredential if available (but Firebase might not populate it immediately)
          
          String displayName = result.user?.displayName ?? 'Apple Kullanıcısı';
          if (displayName.isEmpty && appleCredential.givenName != null) {
            displayName = '${appleCredential.givenName} ${appleCredential.familyName ?? ''}'.trim();
          }

          UserModel userModel = UserModel(
            id: result.user!.uid,
            email: result.user!.email ?? '',
            displayName: displayName,
            // photoURL: result.user!.photoURL, // Apple doesn't provide photo usually
            createdAt: DateTime.now(),
            lastSeen: DateTime.now(),
            emailVerified: true, // Apple IDs are generally considered verified
          );

          await _firestore
              .collection('users')
              .doc(result.user!.uid)
              .set(userModel.toMap());
        } else {
          // Update last seen for existing user
          await _updateLastSeen(result.user!.uid);
        }
      }

      return result;
    } catch (e) {
      print('❌ Apple Sign-In Error: $e');
      throw Exception('Apple ile giriş başarısız: $e');
    }
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      User? user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } catch (e) {
      throw Exception('E-posta doğrulama gönderilemedi: $e');
    }
  }

  // Check email verification status
  Future<bool> isEmailVerified() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await user.reload();
        return user.emailVerified;
      }
      return false;
    } catch (e) {
      throw Exception('E-posta doğrulama durumu kontrol edilemedi: $e');
    }
  }

  // Update email verification status in Firestore
  Future<void> updateEmailVerificationStatus(
      String userId, bool isVerified) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update({'emailVerified': isVerified});
    } catch (e) {
      throw Exception('E-posta doğrulama durumu güncellenemedi: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Çıkış başarısız: $e');
    }
  }

  // Delete Account
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı bulunamadı');
      }

      // Delete user data from Firestore
      // Note: Ideally, use Cloud Functions for recursive deletion usually.
      // Here we delete the main user doc. Collections might remain orphaned if not handled backend-side.
      await _firestore.collection('users').doc(user.uid).delete();

      // Delete the user from Authentication
      await user.delete();
    } catch (e) {
      print('Hesap silme hatası: $e');
      if (e.toString().contains('requires-recent-login')) {
        throw Exception('Hesabınızı silmek için lütfen çıkış yapıp tekrar giriş yapın.');
      }
      throw Exception('Hesap silinemedi: $e');
    }
  }

  // Update last seen
  Future<void> _updateLastSeen(String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update({'lastSeen': Timestamp.now()});
    } catch (e) {
      print('Last seen güncellenemedi: $e');
    }
  }

  // Get user data
  Future<UserModel?> getUserData(String userId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        return UserModel.fromMap({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Kullanıcı bilgileri alınamadı: $e');
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Şifre sıfırlama başarısız: $e');
    }
  }

  // Check if user is verified and can login
  Future<bool> canUserLogin(String userId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      // Check if user is verified
      await user.reload();
      if (user.emailVerified) {
        // Update verification status in Firestore
        await updateEmailVerificationStatus(userId, true);
        return true;
      }

      // Check if user was created more than 5 days ago
      final userData = await getUserData(userId);
      if (userData != null) {
        final daysSinceCreation =
            DateTime.now().difference(userData.createdAt).inDays;

        if (daysSinceCreation >= 5 && !userData.emailVerified) {
          // Disable user account
          await _firestore
              .collection('users')
              .doc(userId)
              .update({'disabled': true});
          return false;
        }
      }

      return true; // Allow login if less than 5 days
    } catch (e) {
      return false;
    }
  }

  // Auto login after successful registration
  Future<UserCredential> autoLoginAfterRegistration(
    String email,
    String password,
  ) async {
    try {
      // Wait a moment for Firebase to process the registration
      await Future.delayed(const Duration(seconds: 2));

      // Sign in with the same credentials (bypass verification check for new users)
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last seen
      if (result.user != null) {
        await _updateLastSeen(result.user!.uid);
      }

      return result;
    } catch (e) {
      throw Exception('Otomatik giriş başarısız: $e');
    }
  }

  // Check if user account is disabled
  Future<bool> isUserDisabled(String userId) async {
    try {
      final userData = await getUserData(userId);
      return userData?.privacySettings['disabled'] == true;
    } catch (e) {
      return false;
    }
  }

  // Re-enable user account after verification
  Future<void> reEnableUser(String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update({'disabled': false});
    } catch (e) {
      throw Exception('Hesap yeniden etkinleştirilemedi: $e');
    }
  }

  // Get user profile
  Future<UserModel> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id; // Ensure document ID is included
        return UserModel.fromMap(data);
      } else {
        throw Exception('Kullanıcı bulunamadı');
      }
    } catch (e) {
      throw Exception('Profil yüklenemedi: $e');
    }
  }

  // Get current user profile
  Future<UserModel> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Kullanıcı girişi yapılmamış');
    }
    return await getUserProfile(user.uid);
  }

  // Stream user by id (real-time updates)
  Stream<UserModel?> streamUser(String userId) {
    return _firestore.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id; // Ensure document ID is included
      return UserModel.fromMap(data);
    });
  }

  // Stream current user (real-time updates)
  Stream<UserModel?> streamCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream<UserModel?>.value(null);
    }
    return streamUser(user.uid);
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? displayName,
    String? bio,
    List<String>? interests,
    List<String>? socialMediaLinks,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final data = <String, dynamic>{};
      if (displayName != null) data['displayName'] = displayName;
      if (bio != null) data['bio'] = bio;
      if (interests != null) data['interests'] = interests;
      if (socialMediaLinks != null) data['socialMediaLinks'] = socialMediaLinks;

      await _firestore.collection('users').doc(user.uid).update(data);

      // Update display name in Firebase Auth if provided
      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }
    } catch (e) {
      throw Exception('Profil güncellenemedi: $e');
    }
  }

  // Compress image to fit within 1MB limit
  Future<XFile> _compressImage(XFile file) async {
    try {
      // Web platform doesn't support flutter_image_compress
      if (kIsWeb) {
        // On web, just return the file and let the size check handle it
        return file;
      }

      const maxSize = 900 * 1024; // 900KB target (leave room for base64 overhead)
      final originalSize = await file.length();
      
      // If already small enough, return as is
      if (originalSize <= maxSize) {
        return file;
      }

      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(
        tempDir.path,
        '${DateTime.now().millisecondsSinceEpoch}_compressed.jpg',
      );

      // Start with quality 85 and reduce if needed
      int quality = 85;
      XFile? compressedFile;
      
      // Try compressing with decreasing quality until we get under the limit
      for (int attempt = 0; attempt < 5; attempt++) {
        final result = await FlutterImageCompress.compressAndGetFile(
          file.path,
          targetPath,
          quality: quality,
          minWidth: 1024, // Max width 1024px
          minHeight: 1024, // Max height 1024px
          format: CompressFormat.jpeg,
        );

        if (result == null) {
          throw Exception('Fotoğraf sıkıştırılamadı');
        }

        compressedFile = result;
        final compressedSize = await compressedFile.length();

        // If we're under the limit, we're done
        if (compressedSize <= maxSize) {
          break;
        }

        // Reduce quality for next attempt
        quality = (quality * 0.7).round();
        if (quality < 30) {
          // If quality is too low, try reducing dimensions
          final smallerResult = await FlutterImageCompress.compressAndGetFile(
            file.path,
            targetPath,
            quality: 70,
            minWidth: 800,
            minHeight: 800,
            format: CompressFormat.jpeg,
          );
          if (smallerResult != null) {
            compressedFile = smallerResult;
            final finalSize = await compressedFile.length();
            if (finalSize <= maxSize) {
              break;
            }
          }
          // Last resort: very small dimensions
          final tinyResult = await FlutterImageCompress.compressAndGetFile(
            file.path,
            targetPath,
            quality: 60,
            minWidth: 600,
            minHeight: 600,
            format: CompressFormat.jpeg,
          );
          if (tinyResult != null) {
            compressedFile = tinyResult;
          }
          break;
        }
      }

      if (compressedFile == null) {
        throw Exception('Fotoğraf sıkıştırılamadı');
      }

      return compressedFile;
    } catch (e) {
      print('Image compression error: $e');
      // If compression fails, return original file (will be handled by size check)
      return file;
    }
  }



  // Update profile photo using Base64 + Firestore (free alternative)
  Future<void> updateProfilePhoto(XFile photoFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Compress image to fit within 1MB limit
      final compressedFile = await _compressImage(photoFile);
      
      // Check final file size
      final fileSize = await compressedFile.length();
      const maxSize = 900 * 1024; // 900KB to be safe (leave room for base64 overhead)
      
      if (fileSize > maxSize) {
        throw Exception(
          'Fotoğraf çok büyük. Otomatik sıkıştırma başarısız oldu. '
          'Lütfen daha küçük bir fotoğraf seçin.'
        );
      }

      // Read compressed file as bytes and convert to base64
      final bytes = await compressedFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      // Always use JPEG format for compressed images
      final base64String = 'data:image/jpeg;base64,$base64Image';

      // Update in Firestore with Base64 data URI
      await _firestore
          .collection('users')
          .doc(user.uid)
          .update({'photoURL': base64String});

      // Update in Firebase Auth (some clients may not support data URIs, but we'll try)
      try {
        await user.updatePhotoURL(base64String);
      } catch (e) {
        // Firebase Auth may not support data URIs, that's okay
        print('Firebase Auth photoURL güncellenemedi (data URI desteklenmiyor olabilir): $e');
      }

      // Clean up temporary compressed file
      // Note: Temporary file cleanup removed to support web build (dart:io/html conflict)

    } catch (e) {
      final errorMessage = e.toString();
      if (errorMessage.contains('çok büyük') || errorMessage.contains('sıkıştırma')) {
        throw e; // Re-throw size/compression errors as-is
      }
      throw Exception('Fotoğraf yüklenemedi: $e');
    }
  }

  // Follow user
  Future<void> followUser(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Get target user to check if profile is private
      final targetUser = await getUserProfile(targetUserId);

      if (targetUser.isPrivateProfile) {
        // Send follow request instead of direct follow
        await _sendFollowRequest(targetUserId);
      } else {
        // Direct follow for public profiles
        await _directFollow(targetUserId);
      }
    } catch (e) {
      print('Follow user error: $e');
      // Don't throw if the follow operation succeeded but notification failed
      rethrow;
    }
  }

  // Direct follow (for public profiles)
  Future<void> _directFollow(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('Kullanıcı girişi yapılmamış');
    }

    // Add to current user's following list
    await _firestore.collection('users').doc(currentUser.uid).update({
      'following': FieldValue.arrayUnion([targetUserId])
    });

    // Add to target user's followers list
    await _firestore.collection('users').doc(targetUserId).update({
      'followers': FieldValue.arrayUnion([currentUser.uid])
    });

    // Create notification for new follower
    try {
      final currentUserData = await getUserData(currentUser.uid);
      if (currentUserData != null) {
        await _firestore.collection('notifications').add({
          'userId': targetUserId,
          'type': 'newFollower',
          'title': 'Yeni Takipçi',
          'message': '${currentUserData.displayName} sizi takip etti',
          'senderId': currentUser.uid,
          'senderName': currentUserData.displayName,
          'senderPhoto': currentUserData.photoURL,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error creating new follower notification: $e');
      // Don't throw - notification failure shouldn't break the follow
    }
  }

  // Send follow request (for private profiles)
  Future<void> _sendFollowRequest(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('Kullanıcı girişi yapılmamış');
    }

    // Add to current user's sent follow requests
    await _firestore.collection('users').doc(currentUser.uid).update({
      'sentFollowRequests': FieldValue.arrayUnion([targetUserId])
    });

    // Add to target user's follow requests
    await _firestore.collection('users').doc(targetUserId).update({
      'followRequests': FieldValue.arrayUnion([currentUser.uid])
    });

    // Create notification for follow request
    try {
      final currentUserData = await getUserData(currentUser.uid);
      if (currentUserData != null) {
        await _firestore.collection('notifications').add({
          'userId': targetUserId,
          'type': 'followRequest',
          'title': 'Yeni Takip İsteği',
          'message': '${currentUserData.displayName} sizi takip etmek istiyor',
          'senderId': currentUser.uid,
          'senderName': currentUserData.displayName,
          'senderPhoto': currentUserData.photoURL,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error creating follow request notification: $e');
      // Don't throw - notification failure shouldn't break the follow request
    }
  }

  // Accept follow request
  Future<void> acceptFollowRequest(String requesterId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Remove from current user's follow requests
      await _firestore.collection('users').doc(currentUser.uid).update({
        'followRequests': FieldValue.arrayRemove([requesterId])
      });

      // Remove from requester's sent follow requests
      await _firestore.collection('users').doc(requesterId).update({
        'sentFollowRequests': FieldValue.arrayRemove([currentUser.uid])
      });

      // Add to current user's followers
      await _firestore.collection('users').doc(currentUser.uid).update({
        'followers': FieldValue.arrayUnion([requesterId])
      });

      // Add to requester's following
      await _firestore.collection('users').doc(requesterId).update({
        'following': FieldValue.arrayUnion([currentUser.uid])
      });

      // Create notifications for both users
      try {
        final currentUserData = await getUserData(currentUser.uid);
        final requesterData = await getUserData(requesterId);

        if (currentUserData != null && requesterData != null) {
          // Notification for the person who sent the request (they got accepted)
          await _firestore.collection('notifications').add({
            'userId': requesterId,
            'type': 'followAccepted',
            'title': 'Takip İsteği Kabul Edildi',
            'message':
                '${currentUserData.displayName} takip isteğinizi kabul etti',
            'senderId': currentUser.uid,
            'senderName': currentUserData.displayName,
            'senderPhoto': currentUserData.photoURL,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });

          // Notification for the person who accepted (new follower)
          await _firestore.collection('notifications').add({
            'userId': currentUser.uid,
            'type': 'newFollower',
            'title': 'Yeni Takipçi',
            'message': '${requesterData.displayName} sizi takip etti',
            'senderId': requesterId,
            'senderName': requesterData.displayName,
            'senderPhoto': requesterData.photoURL,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      } catch (e) {
        print('Error creating follow accepted notifications: $e');
        // Don't throw - notification failure shouldn't break the accept
      }
    } catch (e) {
      throw Exception('Takip isteği kabul edilemedi: $e');
    }
  }

  // Reject follow request
  Future<void> rejectFollowRequest(String requesterId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Remove from current user's follow requests
      await _firestore.collection('users').doc(currentUser.uid).update({
        'followRequests': FieldValue.arrayRemove([requesterId])
      });

      // Remove from requester's sent follow requests
      await _firestore.collection('users').doc(requesterId).update({
        'sentFollowRequests': FieldValue.arrayRemove([currentUser.uid])
      });
    } catch (e) {
      throw Exception('Takip isteği reddedilemedi: $e');
    }
  }

  // Cancel follow request
  Future<void> cancelFollowRequest(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Remove from current user's sent follow requests
      await _firestore.collection('users').doc(currentUser.uid).update({
        'sentFollowRequests': FieldValue.arrayRemove([targetUserId])
      });

      // Remove from target user's follow requests
      await _firestore.collection('users').doc(targetUserId).update({
        'followRequests': FieldValue.arrayRemove([currentUser.uid])
      });
    } catch (e) {
      throw Exception('Takip isteği iptal edilemedi: $e');
    }
  }

  // Check if follow request is sent
  Future<bool> hasFollowRequestSent(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      final userData = await getUserData(currentUser.uid);
      return userData?.sentFollowRequests.contains(targetUserId) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Check if has follow request from user
  Future<bool> hasFollowRequestFrom(String requesterId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      final userData = await getUserData(currentUser.uid);
      return userData?.followRequests.contains(requesterId) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get follow requests count
  Future<int> getFollowRequestsCount() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return 0;

      final userData = await getUserData(currentUser.uid);
      return userData?.followRequests.length ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // Update appointment settings
  Future<void> updateAppointmentSettings({
    bool? isPrivateProfile,
    bool? autoAcceptAppointments,
    List<int>? availableDays,
    Map<String, String>? availableHours,
    int? maxAppointmentsPerDay,
    int? minNoticeHours,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final currentSettings =
          (await getUserData(user.uid))?.appointmentSettings ?? {};
      final updatedSettings = Map<String, dynamic>.from(currentSettings);

      if (isPrivateProfile != null) {
        updatedSettings['isPrivateProfile'] = isPrivateProfile;
      }
      if (autoAcceptAppointments != null) {
        updatedSettings['autoAcceptAppointments'] = autoAcceptAppointments;
        print(
            '🔧 autoAcceptAppointments güncelleniyor: $autoAcceptAppointments');
      }
      if (availableDays != null) {
        updatedSettings['availableDays'] = availableDays;
      }
      if (availableHours != null) {
        updatedSettings['availableHours'] = availableHours;
      }
      if (maxAppointmentsPerDay != null) {
        updatedSettings['maxAppointmentsPerDay'] = maxAppointmentsPerDay;
      }
      if (minNoticeHours != null) {
        updatedSettings['minNoticeHours'] = minNoticeHours;
      }

      print('💾 Firebase\'e kaydediliyor: $updatedSettings');
      await _firestore
          .collection('users')
          .doc(user.uid)
          .update({'appointmentSettings': updatedSettings});
      print('✅ Firebase\'e kaydedildi');
    } catch (e) {
      print('❌ Kaydetme hatası: $e');
      throw Exception('Randevu ayarları güncellenemedi: $e');
    }
  }

  // Unfollow user
  Future<void> unfollowUser(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Remove from current user's following list
      await _firestore.collection('users').doc(currentUser.uid).update({
        'following': FieldValue.arrayRemove([targetUserId])
      });

      // Remove from target user's followers list
      await _firestore.collection('users').doc(targetUserId).update({
        'followers': FieldValue.arrayRemove([currentUser.uid])
      });
    } catch (e) {
      throw Exception('Takibi bırakma işlemi başarısız: $e');
    }
  }

  // Check if following user
  Future<bool> isFollowingUser(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      final userData = await getUserData(currentUser.uid);
      return userData?.following.contains(targetUserId) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get all users (for discovery)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore.collection('users').get();

      // Use a Map to remove duplicates by user ID
      final Map<String, UserModel> uniqueUsers = {};

      for (var doc in querySnapshot.docs) {
        // Ensure the document ID is included in the data
        final data = doc.data();
        data['id'] = doc.id; // Use document ID as the user ID

        final user = UserModel.fromMap(data);
        if (user.id != currentUser.uid) {
          // Only add if not already in map (keeps first occurrence)
          uniqueUsers.putIfAbsent(user.id, () => user);
        }
      }

      return uniqueUsers.values.toList();
    } catch (e) {
      throw Exception('Kullanıcılar yüklenemedi: $e');
    }
  }

  // Update user privacy settings
  Future<void> updateUserPrivacySettings(
    String userId,
    Map<String, dynamic> privacySettings,
    Map<String, dynamic> appointmentSettings,
  ) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'privacySettings': privacySettings,
        'appointmentSettings': appointmentSettings,
      });
    } catch (e) {
      throw Exception('Gizlilik ayarları güncellenemedi: $e');
    }
  }

  // Check if user can send message to another user
  Future<bool> canSendMessage(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      // Get target user's privacy settings
      final targetUserData = await getUserData(targetUserId);
      if (targetUserData == null) return false;

      final whoCanMessage =
          targetUserData.privacySettings['whoCanMessage'] ?? 'everyone';

      // Check based on privacy setting
      if (whoCanMessage == 'everyone') {
        return true;
      } else if (whoCanMessage == 'followers') {
        // Check if current user is following target user
        return targetUserData.followers.contains(currentUser.uid);
      } else if (whoCanMessage == 'nobody') {
        return false;
      }

      return true;
    } catch (e) {
      print('Error checking message permission: $e');
      return false;
    }
  }

  // Check if user can send follow request
  Future<bool> canSendFollowRequest(String targetUserId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      // Can't follow yourself
      if (currentUser.uid == targetUserId) return false;

      // Check if already following
      final isFollowing = await isFollowingUser(targetUserId);
      if (isFollowing) return false;

      // Check if follow request already sent
      final hasRequestSent = await hasFollowRequestSent(targetUserId);
      if (hasRequestSent) return false;

      return true;
    } catch (e) {
      print('Error checking follow request permission: $e');
      return false;
    }
  }

  /// Migration: Set autoAcceptAppointments to false for current user if it's true
  Future<void> migrateAutoAcceptToFalse() async {
    try {
      final user = currentUser;
      if (user == null) return;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return;

      final data = userDoc.data();
      if (data == null) return;

      final appointmentSettings =
          data['appointmentSettings'] as Map<String, dynamic>?;
      if (appointmentSettings == null) return;

      // Only update if it's currently true
      if (appointmentSettings['autoAcceptAppointments'] == true) {
        await _firestore.collection('users').doc(user.uid).update({
          'appointmentSettings.autoAcceptAppointments': false,
        });
        print(
            '✅ Migrated autoAcceptAppointments to false for user ${user.uid}');
      }
    } catch (e) {
      print('❌ Migration error: $e');
      // Don't throw - migration failure shouldn't break the app
    }
  }

  // Get users that current user is following
  Future<List<UserModel>> getFollowingUsers() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return [];

      // Get current user's data to access following list
      final userData = await getUserData(currentUser.uid);
      if (userData == null || userData.following.isEmpty) return [];

      // Get all users that are in the following list
      final followingUsers = <UserModel>[];
      for (final userId in userData.following) {
        final user = await getUserData(userId);
        if (user != null) {
          followingUsers.add(user);
        }
      }

      return followingUsers;
    } catch (e) {
      print('Error getting following users: $e');
      return [];
    }
  }

  // Block user
  Future<void> blockUser(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('Kullanıcı girişi yapılmamış');
    }

    try {
      // 1. Add to blocked users list
      await _firestore.collection('users').doc(currentUser.uid).update({
        'blockedUsers': FieldValue.arrayUnion([targetUserId])
      });

      // 2. Unfollow each other
      
      // Remove target from my followers (force unfollow)
      await _firestore.collection('users').doc(currentUser.uid).update({
        'followers': FieldValue.arrayRemove([targetUserId])
      });
      
      // Remove me from target's following
      await _firestore.collection('users').doc(targetUserId).update({
        'following': FieldValue.arrayRemove([currentUser.uid])
      });

      // Remove target from my following
      await _firestore.collection('users').doc(currentUser.uid).update({
        'following': FieldValue.arrayRemove([targetUserId])
      });
      
      // Remove me from target's followers
      await _firestore.collection('users').doc(targetUserId).update({
        'followers': FieldValue.arrayRemove([currentUser.uid])
      });

      // 3. Cancel any pending requests
      
      // Remove request from target if they sent one
      await _firestore.collection('users').doc(currentUser.uid).update({
        'followRequests': FieldValue.arrayRemove([targetUserId])
      });
      
      await _firestore.collection('users').doc(targetUserId).update({
        'sentFollowRequests': FieldValue.arrayRemove([currentUser.uid])
      });
      
      // Remove request from me if I sent one
      await _firestore.collection('users').doc(currentUser.uid).update({
        'sentFollowRequests': FieldValue.arrayRemove([targetUserId])
      });
      
      await _firestore.collection('users').doc(targetUserId).update({
        'followRequests': FieldValue.arrayRemove([currentUser.uid])
      });

    } catch (e) {
      throw Exception('Kullanıcı engellenemedi: $e');
    }
  }

  // Unblock user
  Future<void> unblockUser(String targetUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('Kullanıcı girişi yapılmamış');
    }

    try {
      await _firestore.collection('users').doc(currentUser.uid).update({
        'blockedUsers': FieldValue.arrayRemove([targetUserId])
      });
    } catch (e) {
      throw Exception('Engel kaldırılamadı: $e');
    }
  }
  
  // Check if user is blocked
  Future<bool> isUserBlocked(String targetUserId) async {
     try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      final doc = await _firestore.collection('users').doc(currentUser.uid).get();
      if (!doc.exists) return false;
      
      final blockedUsers = List<String>.from(doc.data()?['blockedUsers'] ?? []);
      return blockedUsers.contains(targetUserId);
    } catch (e) {
      return false;
    } 
  }

  // Get blocked users list
  Future<List<UserModel>> getBlockedUsers() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return [];

      final doc = await _firestore.collection('users').doc(currentUser.uid).get();
      if (!doc.exists) return [];
      
      final blockedUserIds = List<String>.from(doc.data()?['blockedUsers'] ?? []);
      
      if (blockedUserIds.isEmpty) return [];

      final List<UserModel> blockedUsers = [];
      
      for (String userId in blockedUserIds) {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          final data = userDoc.data()!;
          data['id'] = userDoc.id;
          blockedUsers.add(UserModel.fromMap(data));
        }
      }
      
      return blockedUsers;
    } catch (e) {
      print('Error getting blocked users: $e');
      return [];
    }
  }

  // Report user
  Future<void> reportUser(String reportedUserId, String reason, String description) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('Kullanıcı girişi yapılmamış');
    }

    try {
      await _firestore.collection('reports').add({
        'reporterId': currentUser.uid,
        'reportedUserId': reportedUserId,
        'reason': reason,
        'description': description,
        'status': 'pending', // pending, reviewed, resolved
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Şikayet gönderilemedi: $e');
    }
  }
}
