import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/notification_model.dart';

class NotificationService {
  final _col = FirebaseFirestore.instance.collection('notifications');

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  /// Bildirim yazar. Asla hata fırlatmaz: bildirim gitmedi diye asıl işlem
  /// (randevu, takip, mesaj) başarısız sayılmamalı.
  Future<void> send({
    required String userId,
    required NotificationType type,
    required String actorName,
    String? appointmentId,
    String? detail,
  }) async {
    if (userId == _uid) return;
    final (title, message) = textFor(type, actorName, detail, english: false);
    final id = const Uuid().v4();
    try {
      await _col.doc(id).set(NotificationModel(
            id: id,
            userId: userId,
            title: title,
            message: message,
            type: type,
            timestamp: DateTime.now(),
            senderId: _uid,
            appointmentId: appointmentId,
            data: {'actorName': actorName, if (detail != null) 'detail': detail},
          ).toMap());
    } catch (e) {
      debugPrint('Notification not sent: $e');
    }
  }

  static (String, String) textFor(
      NotificationType type, String actor, String? detail,
      {required bool english}) {
    final d = detail ?? '';
    return switch (type) {
      NotificationType.appointmentRequest => english
          ? ('New appointment request', '$actor requested “$d”.')
          : ('Yeni randevu talebi', '$actor “$d” için randevu istedi.'),
      NotificationType.appointmentAccepted => english
          ? ('Appointment confirmed', '“$d” with $actor is confirmed.')
          : ('Randevu onaylandı', '$actor ile “$d” randevun onaylandı.'),
      NotificationType.appointmentRejected => english
          ? ('Appointment declined', '$actor declined “$d”.')
          : ('Randevu reddedildi', '$actor “$d” talebini reddetti.'),
      NotificationType.appointmentCancelled => english
          ? ('Appointment cancelled', '$actor cancelled “$d”.')
          : ('Randevu iptal edildi', '$actor “$d” randevusunu iptal etti.'),
      NotificationType.appointmentReminder => english
          ? ('Reminder', '“$d” is coming up.')
          : ('Hatırlatma', '“$d” randevun yaklaşıyor.'),
      NotificationType.newFollower => english
          ? ('New follower', '$actor started following you.')
          : ('Yeni takipçi', '$actor seni takip etmeye başladı.'),
      NotificationType.followRequest => english
          ? ('Follow request', '$actor wants to follow you.')
          : ('Takip isteği', '$actor seni takip etmek istiyor.'),
      NotificationType.followAccepted => english
          ? ('Request accepted', '$actor accepted your follow request.')
          : ('İstek kabul edildi', '$actor takip isteğini kabul etti.'),
      NotificationType.newMessage => english
          ? ('New message', '$actor: $d')
          : ('Yeni mesaj', '$actor: $d'),
      NotificationType.system => ('Randeups', d),
    };
  }

  Stream<List<NotificationModel>> getUserNotifications() {
    final uid = _uid;
    if (uid == null) return Stream.value(const []);
    return _col.where('userId', isEqualTo: uid).snapshots().map((snapshot) {
      final list = <NotificationModel>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        // Eski kayıtlarda zaman 'createdAt' alanındadır.
        list.add(NotificationModel.fromMap({
          ...data,
          'id': doc.id,
          'timestamp': data['timestamp'] ?? data['createdAt'],
        }));
      }
      return list..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  Stream<int> getUnreadCount() =>
      getUserNotifications().map((l) => l.where((n) => !n.isRead).length);

  Future<void> markAsRead(String id) => _col.doc(id).update({'isRead': true});

  Future<void> deleteNotification(String id) => _col.doc(id).delete();

  Future<void> markAllAsRead() async {
    final uid = _uid;
    if (uid == null) return;
    final docs = (await _col
            .where('userId', isEqualTo: uid)
            .where('isRead', isEqualTo: false)
            .get())
        .docs;
    await _inBatches(docs, (b, d) => b.update(d.reference, {'isRead': true}));
  }

  Future<void> deleteAllNotifications() async {
    final uid = _uid;
    if (uid == null) return;
    final docs = (await _col.where('userId', isEqualTo: uid).get()).docs;
    await _inBatches(docs, (b, d) => b.delete(d.reference));
  }

  // Firestore toplu yazma başına 500 işleme izin verir.
  Future<void> _inBatches(
      List<QueryDocumentSnapshot> docs,
      void Function(WriteBatch, QueryDocumentSnapshot) apply) async {
    for (var i = 0; i < docs.length; i += 400) {
      final batch = FirebaseFirestore.instance.batch();
      docs.skip(i).take(400).forEach((d) => apply(batch, d));
      await batch.commit();
    }
  }
}
