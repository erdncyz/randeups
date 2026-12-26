import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/appointment_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'app_exception.dart';
import 'auth_service.dart';
import 'notification_service.dart';
import 'stream_utils.dart';

/// Seçilebilir bir randevu başlangıç saati.
class TimeSlot {
  final DateTime start;
  final bool available;
  const TimeSlot(this.start, this.available);
}

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String timeKey(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

DateTime atTime(DateTime day, String hhmm) {
  final p = hhmm.split(':');
  return DateTime(day.year, day.month, day.day, int.tryParse(p[0]) ?? 0,
      p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
}

bool _isActive(AppointmentModel a) =>
    a.status == AppointmentStatus.pending ||
    a.status == AppointmentStatus.accepted;

/// Birinin dolu olduğu aralık. Herkes görebildiği için bilerek kişi, hizmet ya
/// da not taşımaz; randevunun kendisini yalnızca iki tarafı okuyabilir.
class BusyTime {
  final DateTime start;
  final int minutes;
  const BusyTime(this.start, this.minutes);

  bool overlaps(DateTime from, DateTime to) =>
      from.isBefore(start.add(Duration(minutes: minutes))) && to.isAfter(start);

  Map<String, dynamic> toMap() =>
      {'start': Timestamp.fromDate(start), 'minutes': minutes};
}

/// [userId] kişisinin paylaşılacak dolu saatleri (belge kimliği → aralık).
/// Aldığı randevu kendi kimliğiyle durur, böylece talebi gönderen de ekleyip
/// kaldırabilir. Gönderdiği randevuda kimlik yalnızca saattir; iki kişinin
/// kayıtları eşleştirilip kimin kiminle buluştuğu çıkarılamaz.
Map<String, BusyTime> busyTimesOf(
    String userId, List<AppointmentModel> appointments,
    {DateTime? now}) {
  final current = now ?? DateTime.now();
  return {
    for (final a in appointments)
      if (_isActive(a) && a.endTime.isAfter(current))
        a.receiverId == userId
                ? a.id
                : '${a.dateTime.millisecondsSinceEpoch}-${a.duration}':
            BusyTime(a.dateTime, a.duration)
  };
}

/// Bir günün saatlerini, sahibinin ayarlarına ve dolu randevulara göre üretir.
/// Ekran ve kayıt öncesi kontrol aynı fonksiyonu kullanır.
List<TimeSlot> buildDaySlots({
  required UserModel host,
  required DateTime day,
  required int durationMinutes,
  required List<BusyTime> hostBusy,
  List<AppointmentModel> myAppointments = const [],
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  if (!host.availableDays.contains(day.weekday) ||
      host.blockedDates.contains(dateKey(day))) {
    return const [];
  }
  final open = atTime(day, host.availableHours['start'] ?? '09:00');
  final close = atTime(day, host.availableHours['end'] ?? '18:00');
  final length = Duration(minutes: durationMinutes);
  final earliest = current.add(Duration(hours: host.minNoticeHours));
  final hostDay =
      hostBusy.where((b) => dateKey(b.start) == dateKey(day)).toList();
  final full = hostDay.length >= host.maxAppointmentsPerDay;
  final mine = myAppointments.where(_isActive).toList();
  final blocked = (host.blockedTimeSlots[dateKey(day)] ?? const <String>[])
      .map((t) => atTime(day, t))
      .toList();

  final slots = <TimeSlot>[];
  for (var start = open;
      !start.add(length).isAfter(close);
      start = start.add(const Duration(minutes: 30))) {
    final end = start.add(length);
    final free = !full &&
        !start.isBefore(earliest) &&
        !hostDay.any((a) => a.overlaps(start, end)) &&
        !mine.any((a) => a.overlaps(start, end)) &&
        // Kapalı saatler yarım saatlik dilimlerdir.
        !blocked.any((b) =>
            start.isBefore(b.add(const Duration(minutes: 30))) &&
            end.isAfter(b));
    slots.add(TimeSlot(start, free));
  }
  return slots;
}

/// [me], [host] kişisinden randevu isteyebilir mi? Engel varsa nedeni döner.
AppException? bookingBlocker(UserModel me, UserModel host) {
  final follows = host.followers.contains(me.id);
  final who = host.privacySettings['whoCanSendAppointment'] ?? 'everyone';
  if (me.blockedUsers.contains(host.id)) {
    return const AppException(
        'Bu kullanıcıyı engelledin.', "You've blocked this user.");
  }
  if (host.blockedUsers.contains(me.id) || who == 'nobody') {
    return const AppException('Bu kullanıcı randevu talebi almıyor.',
        "This user isn't taking appointment requests.");
  }
  if ((who == 'followers' || host.isPrivateProfile) && !follows) {
    return const AppException('Randevu istemek için önce takip etmelisin.',
        'Follow this user to request an appointment.');
  }
  return null;
}

class AppointmentService {
  final _col = FirebaseFirestore.instance.collection('appointments');
  final _busy = FirebaseFirestore.instance.collection('busy');
  final _auth = AuthService();
  final _notifications = NotificationService();

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AppException('Önce giriş yap.', 'Please sign in first.');
    }
    return uid;
  }

  List<AppointmentModel> _parse(QuerySnapshot<Map<String, dynamic>> s) => s.docs
      .map((d) => AppointmentModel.fromMap({...d.data(), 'id': d.id}))
      .toList();

  /// Kullanıcının gönderdiği ve aldığı randevular, canlı.
  Stream<List<AppointmentModel>> watchAll() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return combineLatest2(_col.where('senderId', isEqualTo: uid).snapshots(),
        _col.where('receiverId', isEqualTo: uid).snapshots(), (a, b) {
      final all = [..._parse(a), ..._parse(b)];
      _shareBusy(uid, all);
      return all.where((x) => !x.deletedBy.contains(uid)).toList()
        ..sort((x, y) => x.dateTime.compareTo(y.dateTime));
    });
  }

  CollectionReference<Map<String, dynamic>> _times(String userId) =>
      _busy.doc(userId).collection('times');

  Future<void> _sharing = Future.value();
  String? _shared;

  /// Dolu saat kaydımı randevularımla eşitler: eksikleri ekler, biten ya da
  /// iptal olanları siler. Bu kayıttan önce alınmış randevular da böyle girer.
  void _shareBusy(String uid, List<AppointmentModel> all) {
    final wanted = busyTimesOf(uid, all);
    final signature = '$uid ${(wanted.keys.toList()..sort()).join(',')}';
    if (signature == _shared) return;
    _shared = signature;
    _sharing = _sharing.then((_) async {
      final have = await _times(uid).get();
      final ids = have.docs.map((d) => d.id).toSet();
      final batch = FirebaseFirestore.instance.batch();
      for (final id in ids.difference(wanted.keys.toSet())) {
        batch.delete(_times(uid).doc(id));
      }
      for (final id in wanted.keys.toSet().difference(ids)) {
        batch.set(_times(uid).doc(id), wanted[id]!.toMap());
      }
      await batch.commit();
    }).catchError((Object e) {
      // Çıkış sırasında ya da bağlantı yokken olur; sonraki açılışta yinelenir.
      _shared = null;
      debugPrint('Busy times not shared: $e');
    });
  }

  /// Hesap silinirken dolu saatler de gider.
  Future<void> clearBusy() async {
    await _sharing;
    final mine = await _times(_uid).get();
    final batch = FirebaseFirestore.instance.batch();
    for (final d in mine.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  Future<List<BusyTime>> _busyOn(String userId, DateTime day) async {
    final from = DateTime(day.year, day.month, day.day);
    final snap = await _times(userId)
        .where('start', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('start',
            isLessThan:
                Timestamp.fromDate(DateTime(day.year, day.month, day.day + 1)))
        .get();
    return [
      for (final d in snap.docs)
        BusyTime((d['start'] as Timestamp).toDate(), d['minutes'] as int)
    ];
  }

  Stream<AppointmentModel?> watchOne(String id) =>
      _col.doc(id).snapshots().map((d) => d.exists
          ? AppointmentModel.fromMap({...d.data()!, 'id': d.id})
          : null);

  Future<List<AppointmentModel>> _mine() async {
    final r = await Future.wait([
      _col.where('senderId', isEqualTo: _uid).get(),
      _col.where('receiverId', isEqualTo: _uid).get(),
    ]);
    return [..._parse(r[0]), ..._parse(r[1])];
  }

  Future<List<TimeSlot>> daySlots(
      UserModel host, DateTime day, int durationMinutes) async {
    final (busy, mine) = await (_busyOn(host.id, day), _mine()).wait;
    return buildDaySlots(
      host: host,
      day: day,
      durationMinutes: durationMinutes,
      hostBusy: busy,
      myAppointments: mine,
    );
  }

  Future<AppointmentModel> createAppointment({
    required String receiverId,
    required String title,
    required DateTime dateTime,
    required int durationMinutes,
    String location = '',
    String description = '',
    num? price,
  }) async {
    final me = await _auth.getUserProfile(_uid);
    final host = await _auth.getUserProfile(receiverId);
    final blocker = bookingBlocker(me, host);
    if (blocker != null) throw blocker;

    // Ekran açıkken başkası saati almış olabilir; yazmadan önce yeniden bak.
    final slots = await daySlots(host, dateTime, durationMinutes);
    if (!slots.any((s) => s.available && s.start == dateTime)) {
      throw const AppException('Bu saat az önce doldu. Başka bir saat seç.',
          'That time was just taken. Please choose another one.');
    }

    final auto = host.autoAcceptAppointments;
    final now = DateTime.now();
    final appointment = AppointmentModel(
      id: const Uuid().v4(),
      senderId: me.id,
      receiverId: receiverId,
      title: title,
      description: description,
      dateTime: dateTime,
      location: location,
      durationMinutes: durationMinutes,
      price: price,
      createdAt: now,
      status: auto ? AppointmentStatus.accepted : AppointmentStatus.pending,
      acceptedAt: auto ? now : null,
    );
    // Saat, randevuyla aynı anda dolu görünsün.
    final batch = FirebaseFirestore.instance.batch()
      ..set(_col.doc(appointment.id), appointment.toMap())
      ..set(_times(receiverId).doc(appointment.id),
          BusyTime(dateTime, durationMinutes).toMap());
    await batch.commit();
    await _notifications.send(
      userId: receiverId,
      type: auto
          ? NotificationType.appointmentAccepted
          : NotificationType.appointmentRequest,
      actorName: me.displayName,
      appointmentId: appointment.id,
      detail: title,
    );
    return appointment;
  }

  Future<void> acceptAppointment(AppointmentModel a) async {
    final me = await _auth.getUserProfile(_uid);
    if (a.dateTime.isBefore(DateTime.now())) {
      throw const AppException('Bu randevunun saati geçmiş.',
          'This appointment time has already passed.');
    }
    final accepted = (await _mine())
        .where((x) => x.id != a.id && x.status == AppointmentStatus.accepted)
        .toList();
    for (final x in accepted) {
      if (x.overlaps(a.dateTime, a.endTime)) {
        throw AppException(
            'Bu saatte onaylı bir randevun var: ${x.title} (${timeKey(x.dateTime)}).',
            'You already have a confirmed appointment then: ${x.title} (${timeKey(x.dateTime)}).');
      }
    }
    final sameDay =
        accepted.where((x) => dateKey(x.dateTime) == dateKey(a.dateTime));
    if (sameDay.length >= me.maxAppointmentsPerDay) {
      throw AppException(
          'Günlük sınırın (${me.maxAppointmentsPerDay}) doldu. Sınırı müsaitlik ayarlarından artırabilirsin.',
          "You've reached your daily limit (${me.maxAppointmentsPerDay}). You can raise it in availability settings.");
    }
    await _col.doc(a.id).update({
      'status': 'accepted',
      'acceptedAt': Timestamp.now(),
    });
    await _notify(a, me, NotificationType.appointmentAccepted);
  }

  Future<void> rejectAppointment(AppointmentModel a) async {
    await _close(a, {'status': 'rejected', 'rejectedAt': Timestamp.now()});
    await _notify(a, await _auth.getUserProfile(_uid),
        NotificationType.appointmentRejected);
  }

  Future<void> cancelAppointment(AppointmentModel a) async {
    await _close(a, {'status': 'cancelled'});
    await _notify(a, await _auth.getUserProfile(_uid),
        NotificationType.appointmentCancelled);
  }

  /// Randevuyu kapatır ve tuttuğu saati aynı anda boşaltır.
  Future<void> _close(AppointmentModel a, Map<String, dynamic> change) =>
      (FirebaseFirestore.instance.batch()
            ..update(_col.doc(a.id), change)
            ..delete(_times(a.receiverId).doc(a.id)))
          .commit();

  Future<void> completeAppointment(AppointmentModel a) =>
      _col.doc(a.id).update({'status': 'completed'});

  /// Yalnızca bu kullanıcının listesinden kaldırır.
  Future<void> deleteAppointment(AppointmentModel a) => _col.doc(a.id).update({
        'deletedBy': FieldValue.arrayUnion([_uid])
      });

  Future<void> _notify(
          AppointmentModel a, UserModel me, NotificationType type) =>
      _notifications.send(
        userId: a.senderId == me.id ? a.receiverId : a.senderId,
        type: type,
        actorName: me.displayName,
        appointmentId: a.id,
        detail: a.title,
      );
}
