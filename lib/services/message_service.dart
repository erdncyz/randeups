import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../models/message_model.dart';
import '../models/notification_model.dart';
import 'app_exception.dart';
import 'auth_service.dart';
import 'notification_service.dart';
import 'stream_utils.dart';

class MessageService {
  final _col = FirebaseFirestore.instance.collection('messages');
  final _auth = AuthService();
  final _notifications = NotificationService();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<void> sendMessage(
      {required String receiverId, required String content}) async {
    final uid = _uid;
    if (uid == null) return;
    final me = await _auth.getUserProfile(uid);
    final other = await _auth.getUserProfile(receiverId);
    if (me.blockedUsers.contains(receiverId)) {
      throw const AppException('Bu kullanıcıyı engelledin.',
          "You've blocked this user.");
    }
    final who = other.privacySettings['whoCanMessage'] ?? 'everyone';
    if (other.blockedUsers.contains(uid) ||
        who == 'nobody' ||
        (who == 'followers' && !other.followers.contains(uid))) {
      throw const AppException('Bu kullanıcı senden mesaj almıyor.',
          "This user isn't accepting messages from you.");
    }
    final id = const Uuid().v4();
    await _col.doc(id).set(MessageModel(
          id: id,
          senderId: uid,
          receiverId: receiverId,
          content: content,
          timestamp: DateTime.now(),
        ).toMap());
    await _notifications.send(
      userId: receiverId,
      type: NotificationType.newMessage,
      actorName: me.displayName,
      detail: content.length > 60 ? '${content.substring(0, 60)}…' : content,
    );
  }

  List<MessageModel> _parse(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map((d) => MessageModel.fromMap({...d.data(), 'id': d.id})).toList();

  /// Her iki yön de canlı dinlenir.
  Stream<List<MessageModel>> getConversation(String otherId) {
    final uid = _uid;
    if (uid == null) return Stream.value(const []);
    Stream<QuerySnapshot<Map<String, dynamic>>> one(String from, String to) =>
        _col
            .where('senderId', isEqualTo: from)
            .where('receiverId', isEqualTo: to)
            .snapshots();
    return combineLatest2(
        one(uid, otherId),
        one(otherId, uid),
        (a, b) => [..._parse(a), ..._parse(b)]
          ..sort((x, y) => x.timestamp.compareTo(y.timestamp)));
  }

  Stream<List<ConversationSummary>> watchConversations() {
    final uid = _uid;
    if (uid == null) return Stream.value(const []);
    return combineLatest2(
        _col.where('senderId', isEqualTo: uid).snapshots(),
        _col.where('receiverId', isEqualTo: uid).snapshots(), (a, b) {
      final groups = <String, List<MessageModel>>{};
      for (final m in [..._parse(a), ..._parse(b)]) {
        final other = m.senderId == uid ? m.receiverId : m.senderId;
        (groups[other] ??= []).add(m);
      }
      return groups.entries.map((e) {
        e.value.sort((x, y) => y.timestamp.compareTo(x.timestamp));
        return ConversationSummary(
          otherUserId: e.key,
          lastMessage: e.value.first,
          unreadCount:
              e.value.where((m) => m.receiverId == uid && !m.isRead).length,
        );
      }).toList()
        ..sort((x, y) =>
            y.lastMessage.timestamp.compareTo(x.lastMessage.timestamp));
    });
  }

  Stream<int> watchUnreadCount() {
    final uid = _uid;
    if (uid == null) return Stream.value(0);
    return _col
        .where('receiverId', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs.length);
  }

  Future<void> markMessagesAsRead(String otherId) async {
    final uid = _uid;
    if (uid == null) return;
    final unread = await _col
        .where('senderId', isEqualTo: otherId)
        .where('receiverId', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .get();
    if (unread.docs.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final d in unread.docs.take(400)) {
      batch.update(d.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> deleteMessage(String id) => _col.doc(id).delete();

  Future<void> clearConversation(String otherId) async {
    final uid = _uid;
    if (uid == null) return;
    final results = await Future.wait([
      _col
          .where('senderId', isEqualTo: uid)
          .where('receiverId', isEqualTo: otherId)
          .get(),
      _col
          .where('senderId', isEqualTo: otherId)
          .where('receiverId', isEqualTo: uid)
          .get(),
    ]);
    final docs = [...results[0].docs, ...results[1].docs];
    for (var i = 0; i < docs.length; i += 400) {
      final batch = FirebaseFirestore.instance.batch();
      for (final d in docs.skip(i).take(400)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }
}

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
