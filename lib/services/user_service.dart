import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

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

  // Search users
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('displayName', isGreaterThanOrEqualTo: query)
          .where('displayName', isLessThan: query + '\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromMap({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    } catch (e) {
      throw Exception('Kullanıcı arama başarısız: $e');
    }
  }

  // Follow user
  Future<void> followUser(String currentUserId, String targetUserId) async {
    try {
      // Add to current user's following list
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .update({
        'following': FieldValue.arrayUnion([targetUserId]),
      });

      // Add to target user's followers list
      await _firestore
          .collection('users')
          .doc(targetUserId)
          .update({
        'followers': FieldValue.arrayUnion([currentUserId]),
      });
    } catch (e) {
      throw Exception('Takip işlemi başarısız: $e');
    }
  }

  // Unfollow user
  Future<void> unfollowUser(String currentUserId, String targetUserId) async {
    try {
      // Remove from current user's following list
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .update({
        'following': FieldValue.arrayRemove([targetUserId]),
      });

      // Remove from target user's followers list
      await _firestore
          .collection('users')
          .doc(targetUserId)
          .update({
        'followers': FieldValue.arrayRemove([currentUserId]),
      });
    } catch (e) {
      throw Exception('Takipten çıkma işlemi başarısız: $e');
    }
  }

  // Get followers
  Stream<List<UserModel>> getFollowers(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .asyncMap((doc) async {
      if (doc.exists) {
        List<String> followerIds = List<String>.from(doc.data()?['followers'] ?? []);
        List<UserModel> followers = [];
        
        for (String followerId in followerIds) {
          UserModel? user = await getUserById(followerId);
          if (user != null) {
            followers.add(user);
          }
        }
        
        return followers;
      }
      return [];
    });
  }

  // Get following
  Stream<List<UserModel>> getFollowing(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .asyncMap((doc) async {
      if (doc.exists) {
        List<String> followingIds = List<String>.from(doc.data()?['following'] ?? []);
        List<UserModel> following = [];
        
        for (String followingId in followingIds) {
          UserModel? user = await getUserById(followingId);
          if (user != null) {
            following.add(user);
          }
        }
        
        return following;
      }
      return [];
    });
  }

  // Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update(data);
    } catch (e) {
      throw Exception('Profil güncellenemedi: $e');
    }
  }

  // Update user photo
  Future<void> updateUserPhoto(String userId, String photoURL) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update({'photoURL': photoURL});
    } catch (e) {
      throw Exception('Profil fotoğrafı güncellenemedi: $e');
    }
  }

  // Check if user is following another user
  Future<bool> isFollowing(String currentUserId, String targetUserId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(currentUserId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        List<String> following = List<String>.from(data?['following'] ?? []);
        return following.contains(targetUserId);
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
