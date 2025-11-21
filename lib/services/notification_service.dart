import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';
// import '../services/auth_service.dart'; // Circular dependency removed

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  // final AuthService _authService = AuthService(); // Circular dependency removed

  // Create notification
  Future<NotificationModel> createNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? senderId,
    String? appointmentId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final notificationId = _uuid.v4();
      final notification = NotificationModel(
        id: notificationId,
        userId: userId,
        title: title,
        message: message,
        type: type,
        timestamp: DateTime.now(),
        senderId: senderId,
        appointmentId: appointmentId,
        data: data,
      );

      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .set(notification.toMap());

      return notification;
    } catch (e) {
      throw Exception('Bildirim oluşturulamadı: $e');
    }
  }

  // Get user notifications
  Stream<List<NotificationModel>> getUserNotifications() {
    // Get current user from Firebase Auth directly
    final currentUser = FirebaseAuth.instance.currentUser?.uid;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: currentUser)
        .snapshots()
        .map((snapshot) {
      final notifications = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // Add document ID to data
        // Handle both 'timestamp' and 'createdAt' fields
        if (data['createdAt'] != null && data['timestamp'] == null) {
          data['timestamp'] = data['createdAt'];
        }
        return NotificationModel.fromMap(data);
      }).toList();

      // Sort by timestamp descending in memory
      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return notifications;
    });
  }

  // Get unread notifications count
  Stream<int> getUnreadCount() {
    // Get current user from Firebase Auth directly
    final currentUser = FirebaseAuth.instance.currentUser?.uid;
    if (currentUser == null) {
      return Stream.value(0);
    }

    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: currentUser)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      throw Exception('Bildirim okundu olarak işaretlenemedi: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: currentUser)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Bildirimler okundu olarak işaretlenemedi: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();
    } catch (e) {
      throw Exception('Bildirim silinemedi: $e');
    }
  }

  // Delete all notifications
  Future<void> deleteAllNotifications() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: currentUser)
          .get();

      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Bildirimler silinemedi: $e');
    }
  }

  // Create appointment request notification
  Future<void> createAppointmentRequestNotification({
    required String receiverId,
    required String senderName,
    required String appointmentTitle,
    required String appointmentId,
  }) async {
    await createNotification(
      userId: receiverId,
      title: 'Yeni Randevu Talebi',
      message:
          '$senderName size "$appointmentTitle" randevusu için talep gönderdi.',
      type: NotificationType.appointmentRequest,
      senderId: FirebaseAuth.instance.currentUser?.uid,
      appointmentId: appointmentId,
    );
  }

  // Create appointment accepted notification
  Future<void> createAppointmentAcceptedNotification({
    required String senderId,
    required String receiverName,
    required String appointmentTitle,
    required String appointmentId,
  }) async {
    await createNotification(
      userId: senderId,
      title: 'Randevu Kabul Edildi',
      message: '$receiverName randevu talebinizi kabul etti.',
      type: NotificationType.appointmentAccepted,
      senderId: FirebaseAuth.instance.currentUser?.uid,
      appointmentId: appointmentId,
    );
  }

  // Create appointment rejected notification
  Future<void> createAppointmentRejectedNotification({
    required String senderId,
    required String receiverName,
    required String appointmentTitle,
    required String appointmentId,
  }) async {
    await createNotification(
      userId: senderId,
      title: 'Randevu Reddedildi',
      message: '$receiverName randevu talebinizi reddetti.',
      type: NotificationType.appointmentRejected,
      senderId: FirebaseAuth.instance.currentUser?.uid,
      appointmentId: appointmentId,
    );
  }

  // Create appointment cancelled notification
  Future<void> createAppointmentCancelledNotification({
    required String otherUserId,
    required String cancellerName,
    required String appointmentTitle,
    required String appointmentId,
  }) async {
    await createNotification(
      userId: otherUserId,
      title: 'Randevu İptal Edildi',
      message: '$cancellerName randevuyu iptal etti.',
      type: NotificationType.appointmentCancelled,
      senderId: FirebaseAuth.instance.currentUser?.uid,
      appointmentId: appointmentId,
    );
  }

  // Create appointment reminder notification
  Future<void> createAppointmentReminderNotification({
    required String userId,
    required String appointmentTitle,
    required DateTime appointmentTime,
    required String appointmentId,
  }) async {
    await createNotification(
      userId: userId,
      title: 'Randevu Hatırlatıcısı',
      message:
          '"$appointmentTitle" randevunuz ${appointmentTime.hour}:${appointmentTime.minute.toString().padLeft(2, '0')} saatinde.',
      type: NotificationType.appointmentReminder,
      appointmentId: appointmentId,
    );
  }

  // Create new follower notification
  Future<void> createNewFollowerNotification({
    required String followedUserId,
    required String followerName,
  }) async {
    await createNotification(
      userId: followedUserId,
      title: 'Yeni Takipçi',
      message: '$followerName sizi takip etmeye başladı.',
      type: NotificationType.newFollower,
      senderId: FirebaseAuth.instance.currentUser?.uid,
    );
  }

  // Create follow request notification
  Future<void> createFollowRequestNotification({
    required String targetUserId,
    required String requesterName,
  }) async {
    await createNotification(
      userId: targetUserId,
      title: 'Takip İsteği',
      message: '$requesterName size takip isteği gönderdi.',
      type: NotificationType.followRequest,
      senderId: FirebaseAuth.instance.currentUser?.uid,
    );
  }

  // Create follow accepted notification
  Future<void> createFollowAcceptedNotification({
    required String requesterId,
    required String accepterName,
  }) async {
    await createNotification(
      userId: requesterId,
      title: 'Takip İsteği Kabul Edildi',
      message: '$accepterName takip isteğinizi kabul etti.',
      type: NotificationType.followAccepted,
      senderId: FirebaseAuth.instance.currentUser?.uid,
    );
  }

  // Create new message notification
  Future<void> createNewMessageNotification({
    required String receiverId,
    required String senderName,
    required String messagePreview,
  }) async {
    await createNotification(
      userId: receiverId,
      title: 'Yeni Mesaj',
      message: '$senderName: $messagePreview',
      type: NotificationType.newMessage,
      senderId: FirebaseAuth.instance.currentUser?.uid,
    );
  }

  // Get notifications by type
  Future<List<NotificationModel>> getNotificationsByType(
      NotificationType type) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: currentUser)
          .where('type', isEqualTo: type.toString().split('.').last)
          .get();

      final notifications = querySnapshot.docs
          .map((doc) => NotificationModel.fromMap(doc.data()))
          .toList();

      // Sort by timestamp descending in memory
      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return notifications;
    } catch (e) {
      throw Exception('Bildirimler yüklenemedi: $e');
    }
  }

  // Helper method to get current user ID
  Future<String?> _getCurrentUserId() async {
    return FirebaseAuth.instance.currentUser?.uid;
  }
}
