import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();

  // Send message
  Future<MessageModel> sendMessage({
    required String receiverId,
    required String content,
    String? imageUrl,
    String? appointmentId,
  }) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final messageId = _uuid.v4();
      final message = MessageModel(
        id: messageId,
        senderId: currentUser,
        receiverId: receiverId,
        content: content,
        timestamp: DateTime.now(),
        imageUrl: imageUrl,
        appointmentId: appointmentId,
      );

      await _firestore
          .collection('messages')
          .doc(messageId)
          .set(message.toMap());

      // Send notification to receiver
      try {
        final currentUser = await _getCurrentUserId();
        if (currentUser != null) {
          final currentUserData = await _authService.getUserData(currentUser);
          if (currentUserData != null) {
            final messagePreview = content.length > 50 
                ? '${content.substring(0, 50)}...' 
                : content;
            await _notificationService.createNewMessageNotification(
              receiverId: receiverId,
              senderName: currentUserData.displayName,
              messagePreview: messagePreview,
            );
          }
        }
      } catch (e) {
        // Notification error shouldn't break the message sending
        print('Bildirim gönderilemedi: $e');
      }

      return message;
    } catch (e) {
      throw Exception('Mesaj gönderilemedi: $e');
    }
  }

  // Get conversation between two users
  Stream<List<MessageModel>> getConversation(String otherUserId) {
    // Get current user from Firebase Auth directly
    final currentUser = FirebaseAuth.instance.currentUser?.uid;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('messages')
        .where('senderId', whereIn: [currentUser, otherUserId])
        .where('receiverId', whereIn: [currentUser, otherUserId])
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data()))
            .toList());
  }

  // Get all conversations for current user
  Future<List<ConversationSummary>> getConversations() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Get all messages where current user is sender or receiver
      final querySnapshot = await _firestore
          .collection('messages')
          .where('senderId', isEqualTo: currentUser)
          .orderBy('timestamp', descending: true)
          .get();

      final receivedQuerySnapshot = await _firestore
          .collection('messages')
          .where('receiverId', isEqualTo: currentUser)
          .orderBy('timestamp', descending: true)
          .get();

      // Combine all messages
      final allMessages = <MessageModel>[];
      allMessages.addAll(querySnapshot.docs.map((doc) => MessageModel.fromMap(doc.data())));
      allMessages.addAll(receivedQuerySnapshot.docs.map((doc) => MessageModel.fromMap(doc.data())));

      // Group messages by conversation
      final conversationMap = <String, List<MessageModel>>{};
      for (final message in allMessages) {
        final otherUserId = message.senderId == currentUser 
            ? message.receiverId 
            : message.senderId;
        
        if (!conversationMap.containsKey(otherUserId)) {
          conversationMap[otherUserId] = [];
        }
        conversationMap[otherUserId]!.add(message);
      }

      // Create conversation summaries
      final conversations = <ConversationSummary>[];
      for (final entry in conversationMap.entries) {
        final messages = entry.value;
        messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        
        final lastMessage = messages.first;
        final unreadCount = messages
            .where((m) => m.receiverId == currentUser && !m.isRead)
            .length;

        conversations.add(ConversationSummary(
          otherUserId: entry.key,
          lastMessage: lastMessage,
          unreadCount: unreadCount,
        ));
      }

      // Sort by last message timestamp
      conversations.sort((a, b) => b.lastMessage.timestamp.compareTo(a.lastMessage.timestamp));
      
      return conversations;
    } catch (e) {
      throw Exception('Sohbetler yüklenemedi: $e');
    }
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String otherUserId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('messages')
          .where('senderId', isEqualTo: otherUserId)
          .where('receiverId', isEqualTo: currentUser)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Mesajlar okundu olarak işaretlenemedi: $e');
    }
  }

  // Get unread message count
  Future<int> getUnreadMessageCount() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) return 0;

      final querySnapshot = await _firestore
          .collection('messages')
          .where('receiverId', isEqualTo: currentUser)
          .where('isRead', isEqualTo: false)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Check if user is the sender
      final messageDoc = await _firestore
          .collection('messages')
          .doc(messageId)
          .get();

      if (!messageDoc.exists) {
        throw Exception('Mesaj bulunamadı');
      }

      final message = MessageModel.fromMap(messageDoc.data()!);
      if (message.senderId != currentUser) {
        throw Exception('Bu mesajı silemezsiniz');
      }

      await _firestore
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      throw Exception('Mesaj silinemedi: $e');
    }
  }

  // Get messages for specific appointment
  Future<List<MessageModel>> getAppointmentMessages(String appointmentId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('messages')
          .where('appointmentId', isEqualTo: appointmentId)
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Randevu mesajları yüklenemedi: $e');
    }
  }

  // Helper method to get current user ID
  Future<String?> _getCurrentUserId() async {
    return FirebaseAuth.instance.currentUser?.uid;
  }
}

// Helper class for conversation summary
class ConversationSummary {
  final String otherUserId;
  final MessageModel lastMessage;
  final int unreadCount;

  ConversationSummary({
    required this.otherUserId,
    required this.lastMessage,
    required this.unreadCount,
  });
}
