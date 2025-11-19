import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../services/notification_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final NotificationService _notificationService = NotificationService(); // Circular dependency removed
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb
        ? '194399373985-mhptfmnk0vsilbfq4jetusg3jc5kqlgu.apps.googleusercontent.com' // Web client ID
        : null, // Mobile will use default configuration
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

      // Update last seen and clean photo URL if needed
      if (result.user != null) {
        await _updateLastSeen(result.user!.uid);
        await _cleanAndUpdatePhotoUrl(result.user!.uid);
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
      // Sign out first to clear any existing session
      await _googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception('Google girişi iptal edildi');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      UserCredential result = await _auth.signInWithCredential(credential);

      if (result.user != null) {
        // Get high-quality photo URL from Google
        String? photoURL = result.user!.photoURL;
        
        // Clean and optimize the photo URL
        if (photoURL != null && photoURL.isNotEmpty) {
          try {
            // Parse the URL to ensure it's valid
            final uri = Uri.parse(photoURL);
            
            if (uri.host.contains('googleusercontent.com')) {
              // Remove all size parameters (=s96-c, =s400-c, etc.)
              String cleanUrl = photoURL;
              
              // Remove everything after and including the first '=' character
              // This handles cases like: url=s96-c or url=s96-c=s400-c
              if (cleanUrl.contains('=')) {
                cleanUrl = cleanUrl.substring(0, cleanUrl.indexOf('='));
              }
              
              // Add the desired size parameter
              photoURL = '$cleanUrl=s400-c';
            }
            
            print('✅ Cleaned Photo URL: $photoURL');
          } catch (e) {
            print('⚠️ Error parsing photo URL: $e');
            // Keep original URL if parsing fails
          }
        }
        
        print('Google Sign In - Photo URL: $photoURL');
        print('Google Sign In - User Email: ${result.user!.email}');
        print('Google Sign In - User Name: ${result.user!.displayName}');
        
        // Check if user exists in Firestore
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(result.user!.uid).get();

        if (!userDoc.exists) {
          // Create new user document for Google sign-in
          UserModel userModel = UserModel(
            id: result.user!.uid,
            email: result.user!.email!,
            displayName: result.user!.displayName ?? 'Kullanıcı',
            photoURL: photoURL,
            createdAt: DateTime.now(),
            lastSeen: DateTime.now(),
            emailVerified: result.user!.emailVerified,
          );

          await _firestore
              .collection('users')
              .doc(result.user!.uid)
              .set(userModel.toMap());
          
          print('✅ New user created with photoURL: $photoURL');
        } else {
          // Always update photoURL, displayName and other fields for existing user
          final updateData = {
            'lastSeen': Timestamp.now(),
            'displayName': result.user!.displayName ?? 'Kullanıcı',
            'emailVerified': result.user!.emailVerified,
          };
          
          // Only update photoURL if it's not null and not empty
          if (photoURL != null && photoURL.isNotEmpty) {
            updateData['photoURL'] = photoURL;
          }
          
          await _firestore.collection('users').doc(result.user!.uid).update(updateData);
          
          print('Existing user updated with photoURL: $photoURL');
        }
        
        // Force reload user to get updated photoURL
        await result.user!.reload();
        final updatedUser = _auth.currentUser;
        print('After reload - Photo URL: ${updatedUser?.photoURL}');
      }

      return result;
    } catch (e) {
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

  // Clean and update photo URL if it's malformed
  Future<void> _cleanAndUpdatePhotoUrl(String userId) async {
    try {
      final userData = await getUserData(userId);
      if (userData?.photoURL != null && userData!.photoURL!.isNotEmpty) {
        final photoUrl = userData.photoURL!;
        
        // Check if it's a Google photo URL that needs cleaning
        if (photoUrl.contains('googleusercontent.com') && photoUrl.contains('=')) {
          String cleanUrl = photoUrl;
          
          // Remove all size parameters
          if (cleanUrl.contains('=')) {
            cleanUrl = cleanUrl.substring(0, cleanUrl.indexOf('='));
          }
          
          final newPhotoUrl = '$cleanUrl=s400-c';
          
          // Only update if the URL changed
          if (newPhotoUrl != photoUrl) {
            await _firestore
                .collection('users')
                .doc(userId)
                .update({'photoURL': newPhotoUrl});
            print('✅ Photo URL cleaned and updated: $newPhotoUrl');
          }
        }
      }
    } catch (e) {
      print('⚠️ Photo URL temizlenemedi: $e');
      // Don't throw, this is not critical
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

  // Update profile photo
  Future<void> updateProfilePhoto(File photoFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Upload to Firebase Storage
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_photos')
          .child('${user.uid}.jpg');

      await ref.putFile(photoFile);
      final photoURL = await ref.getDownloadURL();

      // Update in Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .update({'photoURL': photoURL});

      // Update in Firebase Auth
      await user.updatePhotoURL(photoURL);
    } catch (e) {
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

    // Send notification
    try {
      final currentUserData = await getUserData(currentUser.uid);
      if (currentUserData != null) {
        final notificationService = NotificationService();
        await notificationService.createFollowRequestNotification(
          targetUserId: targetUserId,
          requesterName: currentUserData.displayName,
        );
      }
    } catch (e) {
      print('Bildirim gönderilemedi: $e');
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

      // Send notification
      try {
        final currentUserData = await getUserData(currentUser.uid);
        if (currentUserData != null) {
          final notificationService = NotificationService();
          await notificationService.createFollowAcceptedNotification(
            requesterId: requesterId,
            accepterName: currentUserData.displayName,
          );
        }
      } catch (e) {
        print('Bildirim gönderilemedi: $e');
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
    List<String>? blockedDates,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final currentSettings =
          (await getUserData(user.uid))?.appointmentSettings ?? {};
      final updatedSettings = Map<String, dynamic>.from(currentSettings);

      if (isPrivateProfile != null)
        updatedSettings['isPrivateProfile'] = isPrivateProfile;
      if (autoAcceptAppointments != null)
        updatedSettings['autoAcceptAppointments'] = autoAcceptAppointments;
      if (availableDays != null)
        updatedSettings['availableDays'] = availableDays;
      if (availableHours != null)
        updatedSettings['availableHours'] = availableHours;
      if (maxAppointmentsPerDay != null)
        updatedSettings['maxAppointmentsPerDay'] = maxAppointmentsPerDay;
      if (minNoticeHours != null)
        updatedSettings['minNoticeHours'] = minNoticeHours;
      if (blockedDates != null)
        updatedSettings['blockedDates'] = blockedDates;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .update({'appointmentSettings': updatedSettings});
    } catch (e) {
      throw Exception('Randevu ayarları güncellenemedi: $e');
    }
  }

  // Block a specific date
  Future<void> blockDate(DateTime date) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final userData = await getUserData(user.uid);
      final blockedDates = List<String>.from(userData?.blockedDates ?? []);
      
      if (!blockedDates.contains(dateStr)) {
        blockedDates.add(dateStr);
        await updateAppointmentSettings(blockedDates: blockedDates);
      }
    } catch (e) {
      throw Exception('Gün kapatılamadı: $e');
    }
  }

  // Unblock a specific date
  Future<void> unblockDate(DateTime date) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final userData = await getUserData(user.uid);
      final blockedDates = List<String>.from(userData?.blockedDates ?? []);
      
      blockedDates.remove(dateStr);
      await updateAppointmentSettings(blockedDates: blockedDates);
    } catch (e) {
      throw Exception('Gün açılamadı: $e');
    }
  }

  // Check if a date is blocked
  Future<bool> isDateBlocked(DateTime date) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final userData = await getUserData(user.uid);
      return userData?.blockedDates.contains(dateStr) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Block a specific time slot
  Future<void> blockTimeSlot(DateTime dateTime) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final dateStr = '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
      final timeStr = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      
      final userData = await getUserData(user.uid);
      final blockedTimeSlots = Map<String, dynamic>.from(userData?.blockedTimeSlots ?? {});
      
      if (!blockedTimeSlots.containsKey(dateStr)) {
        blockedTimeSlots[dateStr] = [];
      }
      
      final timeSlots = List<String>.from(blockedTimeSlots[dateStr] ?? []);
      if (!timeSlots.contains(timeStr)) {
        timeSlots.add(timeStr);
        blockedTimeSlots[dateStr] = timeSlots;
        
        await _firestore.collection('users').doc(user.uid).update({
          'appointmentSettings.blockedTimeSlots': blockedTimeSlots,
        });
      }
    } catch (e) {
      throw Exception('Saat kapatılamadı: $e');
    }
  }

  // Unblock a specific time slot
  Future<void> unblockTimeSlot(DateTime dateTime) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final dateStr = '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
      final timeStr = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      
      final userData = await getUserData(user.uid);
      final blockedTimeSlots = Map<String, dynamic>.from(userData?.blockedTimeSlots ?? {});
      
      if (blockedTimeSlots.containsKey(dateStr)) {
        final timeSlots = List<String>.from(blockedTimeSlots[dateStr] ?? []);
        timeSlots.remove(timeStr);
        
        if (timeSlots.isEmpty) {
          blockedTimeSlots.remove(dateStr);
        } else {
          blockedTimeSlots[dateStr] = timeSlots;
        }
        
        await _firestore.collection('users').doc(user.uid).update({
          'appointmentSettings.blockedTimeSlots': blockedTimeSlots,
        });
      }
    } catch (e) {
      throw Exception('Saat açılamadı: $e');
    }
  }

  // Get blocked time slots for a specific date
  Future<List<String>> getBlockedTimeSlotsForDate(DateTime date) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final userData = await getUserData(user.uid);
      final blockedTimeSlots = userData?.blockedTimeSlots ?? {};
      return List<String>.from(blockedTimeSlots[dateStr] ?? []);
    } catch (e) {
      return [];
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

  // Check if user can send message to another user
  Future<bool> canSendMessage(String targetUserId) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return false;

      final targetUser = await getUserProfile(targetUserId);
      final whoCanMessage = targetUser.privacySettings['whoCanMessage'] ?? 'everyone';

      switch (whoCanMessage) {
        case 'everyone':
          return true;
        case 'followers':
          return targetUser.followers.contains(currentUserId);
        case 'nobody':
          return false;
        default:
          return true;
      }
    } catch (e) {
      return false;
    }
  }

  // Check if user can send follow request to another user
  Future<bool> canSendFollowRequest(String targetUserId) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return false;

      final targetUser = await getUserProfile(targetUserId);
      final whoCanFollow = targetUser.privacySettings['whoCanFollow'] ?? 'everyone';

      switch (whoCanFollow) {
        case 'everyone':
          return true;
        case 'followers':
          return targetUser.followers.contains(currentUserId);
        case 'nobody':
          return false;
        default:
          return true;
      }
    } catch (e) {
      return false;
    }
  }
}
