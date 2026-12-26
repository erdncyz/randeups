import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/appointment_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import '../services/appointment_service.dart';
import '../services/auth_service.dart';
import '../services/message_service.dart';
import '../services/notification_service.dart';

enum SessionState { loading, welcome, signedOut, verifyEmail, setup, ready }

/// Oturumun ve oturuma ait canlı verinin tek kaynağı.
class Session extends ChangeNotifier {
  final AuthService auth = AuthService();
  final AppointmentService appointmentService = AppointmentService();
  final MessageService messageService = MessageService();
  final NotificationService notificationService = NotificationService();

  Session() {
    _init();
  }

  bool _seenWelcome = false;
  bool _started = false;
  User? _user;
  UserModel? _me;
  UserModel? _lastMe;
  Timer? _missingProfile;
  StreamSubscription<User?>? _authSub;
  final List<StreamSubscription<Object?>> _subs = [];
  final Map<String, UserModel> _people = {};
  final Set<String> _fetching = {};
  final Set<String> _gone = {};

  /// Henüz yüklenmediyse null.
  List<AppointmentModel>? appointments;
  List<ConversationSummary>? conversations;
  List<NotificationModel>? notifications;
  bool loadFailed = false;

  int get unreadNotifications =>
      (notifications ?? const []).where((n) => !n.isRead).length;

  final _arrivals = StreamController<NotificationModel>.broadcast();

  DateTime _since = DateTime.now();

  /// Uygulama açıkken gelen bildirimler (anlık gösterim için).
  Stream<NotificationModel> get arrivals => _arrivals.stream;

  /// Şu an ekranda olan sohbet; onun mesajları ayrıca bildirilmez.
  String? openChat;

  int get unreadMessages =>
      conversations?.fold<int>(0, (n, c) => n + c.unreadCount) ?? 0;

  /// Onayımı bekleyen talepler.
  List<AppointmentModel> get incomingRequests => (appointments ?? [])
      .where((a) =>
          a.receiverId == me.id &&
          a.status == AppointmentStatus.pending &&
          !a.isPast)
      .toList();

  /// Çıkış animasyonu sırasında açık ekranlar boşa düşmesin diye son profili korur.
  UserModel get me =>
      _me ??
      _lastMe ??
      UserModel(
          id: '',
          email: '',
          displayName: '',
          createdAt: DateTime.now(),
          lastSeen: DateTime.now());

  String? get userId => _user?.uid;

  SessionState get state {
    if (!_started) return SessionState.loading;
    if (_user == null) {
      return _seenWelcome ? SessionState.signedOut : SessionState.welcome;
    }
    if (auth.mustVerifyEmail) return SessionState.verifyEmail;
    if (_me == null) return SessionState.loading;
    if (!_me!.onboarded) return SessionState.setup;
    return SessionState.ready;
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _seenWelcome = prefs.getBool('hasSeenOnboarding') ?? false;
    } catch (_) {}
    _authSub = auth.authStateChanges.listen(_onUser);
  }

  Future<void> finishWelcome() async {
    _seenWelcome = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
  }

  void _onUser(User? user) {
    _started = true;
    if (user?.uid != _user?.uid || user == null) {
      _stop();
      _user = user;
      if (user != null) _start(user);
    }
    notifyListeners();
  }

  void _stop() {
    _missingProfile?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _people.clear();
    _fetching.clear();
    _gone.clear();
    _me = null;
    appointments = null;
    conversations = null;
    notifications = null;
    openChat = null;
    loadFailed = false;
  }

  void _start(User user) {
    _since = DateTime.now();
    void fail(Object e) {
      // Çıkıştan hemen sonra dinleyiciler izin hatası verir; bu bir arıza değil.
      final current = auth.currentUser;
      if (current?.uid != user.uid) {
        if (_user?.uid == user.uid) _onUser(current);
        return;
      }
      debugPrint('Session stream failed: $e');
      loadFailed = true;
      notifyListeners();
    }

    _subs.addAll([
      auth.streamUser(user.uid).listen((me) {
        _me = me;
        if (me != null) {
          _lastMe = me;
          _missingProfile?.cancel();
        } else {
          // Kayıt sürüyor olabilir; birazdan hâlâ yoksa profili tamamlat.
          _missingProfile ??= Timer(const Duration(seconds: 6), () {
            auth.ensureUserDocument().catchError(fail);
          });
        }
        notifyListeners();
      }, onError: fail),
      appointmentService.watchAll().listen((list) {
        appointments = list;
        notifyListeners();
      }, onError: fail),
      messageService.watchConversations().listen((list) {
        conversations = list;
        notifyListeners();
      }, onError: fail),
      notificationService
          .getUserNotifications()
          .listen(_onNotifications, onError: fail),
    ]);
    auth.touchLastSeen();
  }

  void _onNotifications(List<NotificationModel> list) {
    final known = {...?notifications?.map((n) => n.id)};
    notifications = list;
    notifyListeners();
    for (final n in list.where((n) => !n.isRead)) {
      if (n.type == NotificationType.newMessage && n.senderId == openChat) {
        notificationService.markAsRead(n.id).catchError((_) {});
      } else if (!known.contains(n.id) && n.timestamp.isAfter(_since)) {
        // Liste önce telefondaki kopyadan, sonra sunucudan gelir; eskiler
        // ikinci seferde de yeni görünür. Yalnızca oturum açıldıktan sonra
        // oluşanları duyur.
        _arrivals.add(n);
        return;
      }
    }
  }

  /// Sohbet açıldı: o kişinin mesaj bildirimleri de görülmüş sayılır.
  void enterChat(String userId) {
    openChat = userId;
    for (final n in notifications ?? const <NotificationModel>[]) {
      if (!n.isRead &&
          n.type == NotificationType.newMessage &&
          n.senderId == userId) {
        notificationService.markAsRead(n.id).catchError((_) {});
      }
    }
  }

  void leaveChat(String userId) {
    if (openChat == userId) openChat = null;
  }

  void retry() {
    final user = _user;
    if (user == null) return;
    _stop();
    _start(user);
    notifyListeners();
  }

  /// Yeniden değerlendir (ör. e-posta doğrulandıktan sonra).
  void refresh() => notifyListeners();

  /// Bellekteki kişi; yoksa arka planda getirir ve dinleyicileri uyarır.
  UserModel? person(String id) {
    if (id == me.id) return me;
    final hit = _people[id];
    if (hit == null && _fetching.add(id)) {
      auth.getUserData(id).then((u) {
        if (u != null) {
          _people[id] = u;
        } else {
          _gone.add(id);
        }
        notifyListeners();
      }).catchError((Object e) {
        _fetching.remove(id);
      });
    }
    return hit;
  }

  /// Hesabı silinmiş kişi.
  bool isGone(String id) => _gone.contains(id);

  /// Hesabı siler; karşı tarafta sahipsiz randevu kalmasın diye önce ileri
  /// tarihli randevuları iptal edip bildirir.
  Future<void> deleteAccount({String? password}) => auth.deleteAccount(
      password: password,
      onVerified: () async {
        final open = (appointments ?? const <AppointmentModel>[])
            .where((a) =>
                !a.isPast &&
                (a.status == AppointmentStatus.pending ||
                    a.status == AppointmentStatus.accepted))
            .toList();
        for (final a in open) {
          await appointmentService.cancelAppointment(a);
        }
        await appointmentService.clearBusy();
      });

  void remember(UserModel user) => _people[user.id] = user;

  @override
  void dispose() {
    _authSub?.cancel();
    _arrivals.close();
    _stop();
    super.dispose();
  }
}
