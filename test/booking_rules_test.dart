import 'package:flutter_test/flutter_test.dart';
import 'package:randeups/models/appointment_model.dart';
import 'package:randeups/models/user_model.dart';
import 'package:randeups/services/appointment_service.dart';

UserModel user(String id,
        {Map<String, dynamic> settings = const {},
        Map<String, dynamic> privacy = const {},
        List<String> followers = const [],
        List<String> blocked = const []}) =>
    UserModel(
      id: id,
      email: '',
      displayName: id,
      createdAt: DateTime(2030),
      lastSeen: DateTime(2030),
      followers: followers,
      blockedUsers: blocked,
      privacySettings: privacy,
      appointmentSettings: {
        'availableDays': [1, 2, 3, 4, 5],
        'availableHours': {'start': '09:00', 'end': '12:00'},
        'minNoticeHours': 0,
        'maxAppointmentsPerDay': 5,
        ...settings,
      },
    );

AppointmentModel booking(DateTime at, int minutes,
        [AppointmentStatus status = AppointmentStatus.accepted]) =>
    AppointmentModel(
      id: '$at',
      senderId: 'x',
      receiverId: 'host',
      title: 't',
      description: '',
      dateTime: at,
      location: '',
      durationMinutes: minutes,
      createdAt: at,
      status: status,
    );

void main() {
  final monday = DateTime(2030, 1, 7);
  DateTime at(int h, [int m = 0]) => DateTime(2030, 1, 7, h, m);
  List<String> free(UserModel host,
          {int minutes = 30,
          List<AppointmentModel> taken = const [],
          List<AppointmentModel> mine = const [],
          DateTime? now,
          DateTime? day}) =>
      buildDaySlots(
        host: host,
        day: day ?? monday,
        durationMinutes: minutes,
        hostBusy:
            busyTimesOf('host', taken, now: DateTime(2030)).values.toList(),
        myAppointments: mine,
        now: now ?? DateTime(2030),
      ).where((s) => s.available).map((s) => timeKey(s.start)).toList();

  test('son randevu kapanıştan önce biter', () {
    expect(free(user('host')).last, '11:30');
    expect(free(user('host'), minutes: 60).last, '11:00');
    expect(free(user('host'), minutes: 240), isEmpty);
  });

  test('kapalı gün ve kapatılmış tarih boş döner', () {
    expect(free(user('host'), day: DateTime(2030, 1, 6)), isEmpty);
    expect(
        free(user('host', settings: {
          'blockedDates': ['2030-01-07']
        })),
        isEmpty);
  });

  test('çakışan randevular elenir, bitişik olanlar kalır', () {
    final taken = [booking(at(10), 60)];
    expect(
        free(user('host'), taken: taken), ['09:00', '09:30', '11:00', '11:30']);
    expect(free(user('host'), minutes: 60, taken: taken), ['09:00', '11:00']);
    expect(
        free(user('host'), mine: taken), ['09:00', '09:30', '11:00', '11:30']);
  });

  test('reddedilen ve iptal edilen randevu saati tutmaz', () {
    for (final s in [AppointmentStatus.rejected, AppointmentStatus.cancelled]) {
      expect(free(user('host'), taken: [booking(at(10), 60, s)]), hasLength(6));
    }
  });

  test('paylaşılan dolu saat kimseyi ele vermez', () {
    final a = booking(at(10), 60);
    final host = busyTimesOf('host', [a], now: DateTime(2030));
    final guest = busyTimesOf('x', [a], now: DateTime(2030));
    expect(host.values.single.toMap().keys, ['start', 'minutes']);
    // Aynı randevunun iki kaydı kimlikten eşleştirilemez.
    expect(host.keys.single, a.id);
    expect(guest.keys.single, isNot(contains(a.id)));
    expect(busyTimesOf('host', [a], now: at(11, 1)), isEmpty);
  });

  test('günlük sınır dolunca saat kalmaz', () {
    expect(
        free(user('host', settings: {'maxAppointmentsPerDay': 1}),
            taken: [booking(at(9), 30)]),
        isEmpty);
  });

  test('en az süre ve kapatılmış saat uygulanır', () {
    expect(
        free(user('host', settings: {'minNoticeHours': 2}), now: at(8)).first,
        '10:00');
    expect(
        free(
            user('host', settings: {
              'blockedTimeSlots': {
                '2030-01-07': ['10:00']
              }
            }),
            minutes: 60),
        ['09:00', '10:30', '11:00']);
  });

  test('kim randevu alabilir', () {
    final me = user('me');
    expect(bookingBlocker(me, user('host')), isNull);
    expect(bookingBlocker(me, user('host', blocked: ['me'])), isNotNull);
    expect(
        bookingBlocker(
            me, user('host', privacy: {'whoCanSendAppointment': 'nobody'})),
        isNotNull);
    final private = {'isPrivateProfile': true};
    expect(bookingBlocker(me, user('host', settings: private)), isNotNull);
    expect(
        bookingBlocker(me, user('host', settings: private, followers: ['me'])),
        isNull);
  });
}
