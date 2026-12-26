import 'package:cloud_firestore/cloud_firestore.dart';

/// İşletmenin sunduğu, randevu alınabilen hizmet.
class ServiceModel {
  final String id;
  final String name;
  final int durationMinutes;
  final num price;

  const ServiceModel({
    required this.id,
    required this.name,
    this.durationMinutes = 30,
    this.price = 0,
  });

  factory ServiceModel.fromMap(Map<String, dynamic> m) => ServiceModel(
        id: m['id']?.toString() ?? '',
        name: m['name']?.toString() ?? '',
        durationMinutes: (m['durationMinutes'] as num?)?.toInt() ?? 30,
        price: (m['price'] as num?) ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'durationMinutes': durationMinutes,
        'price': price,
      };
}

DateTime _date(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoURL;
  final String? bio;
  final List<String> interests;
  final List<String> socialMediaLinks;
  final List<String> followers;
  final List<String> following;
  final List<String> followRequests; // Takip istekleri
  final List<String> sentFollowRequests; // Gönderilen takip istekleri
  final List<String> blockedUsers; // Engellenen kullanıcılar
  final Map<String, dynamic> privacySettings;
  final Map<String, dynamic> appointmentSettings; // Randevu ayarları
  final DateTime createdAt;
  final DateTime lastSeen;
  final String? timezone;
  final String language;
  final bool emailVerified;
  final bool disabled;
  final String accountType; // 'personal' | 'business'
  final Map<String, dynamic> business; // category, phone, address
  final List<ServiceModel> services;
  final bool onboarded; // Sosyal girişte hesap türü seçildi mi?

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoURL,
    this.bio,
    this.interests = const [],
    this.socialMediaLinks = const [],
    this.followers = const [],
    this.following = const [],
    this.followRequests = const [], // Takip istekleri
    this.sentFollowRequests = const [], // Gönderilen takip istekleri
    this.blockedUsers = const [], // Engellenen kullanıcılar
    this.privacySettings = const {},
    this.appointmentSettings = const {
      'isPrivateProfile': false, // Profil gizli mi?
      'autoAcceptAppointments': false, // Randevular otomatik onaylansın mı?
      'availableDays': [1, 2, 3, 4, 5, 6, 7], // 1=Pazartesi, 7=Pazar
      'availableHours': {
        'start': '09:00',
        'end': '18:00',
      },
      'maxAppointmentsPerDay': 5,
      'minNoticeHours': 2, // En az kaç saat önceden randevu alınabilir
      'blockedDates': [], // Kapalı günler (ISO 8601 format: 'yyyy-MM-dd')
      'blockedTimeSlots':
          {}, // Kapalı saatler (Map<String, List<String>> - 'yyyy-MM-dd': ['09:00', '10:00'])
    },
    required this.createdAt,
    required this.lastSeen,
    this.timezone,
    this.language = 'tr',
    this.emailVerified = false,
    this.disabled = false,
    this.accountType = 'personal',
    this.business = const {},
    this.services = const [],
    this.onboarded = true,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoURL: map['photoURL'],
      bio: map['bio'],
      interests: List<String>.from(map['interests'] ?? []),
      socialMediaLinks: List<String>.from(map['socialMediaLinks'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      followRequests: List<String>.from(map['followRequests'] ?? []),
      sentFollowRequests: List<String>.from(map['sentFollowRequests'] ?? []),
      blockedUsers: List<String>.from(map['blockedUsers'] ?? []),
      privacySettings: Map<String, dynamic>.from(map['privacySettings'] ?? {}),
      appointmentSettings:
          Map<String, dynamic>.from(map['appointmentSettings'] ??
              {
                'isPrivateProfile': false,
                'autoAcceptAppointments': false,
                'availableDays': [1, 2, 3, 4, 5, 6, 7],
                'availableHours': {
                  'start': '09:00',
                  'end': '18:00',
                },
                'maxAppointmentsPerDay': 5,
                'minNoticeHours': 2,
                'blockedDates': [],
              }),
      createdAt: _date(map['createdAt']),
      lastSeen: _date(map['lastSeen']),
      timezone: map['timezone'],
      language: map['language'] ?? 'tr',
      emailVerified: map['emailVerified'] ?? false,
      disabled: map['disabled'] ?? false,
      accountType: map['accountType'] ?? 'personal',
      business: Map<String, dynamic>.from(map['business'] ?? {}),
      services: ((map['services'] as List?) ?? [])
          .whereType<Map>()
          .map((e) => ServiceModel.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      onboarded: map['onboarded'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'bio': bio,
      'interests': interests,
      'socialMediaLinks': socialMediaLinks,
      'followers': followers,
      'following': following,
      'followRequests': followRequests,
      'sentFollowRequests': sentFollowRequests,
      'blockedUsers': blockedUsers,
      'privacySettings': privacySettings,
      'appointmentSettings': appointmentSettings,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSeen': Timestamp.fromDate(lastSeen),
      'timezone': timezone,
      'language': language,
      'emailVerified': emailVerified,
      'disabled': disabled,
      'accountType': accountType,
      'business': business,
      'services': services.map((e) => e.toMap()).toList(),
      'onboarded': onboarded,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoURL,
    String? bio,
    List<String>? interests,
    List<String>? socialMediaLinks,
    List<String>? followers,
    List<String>? following,
    List<String>? followRequests,
    List<String>? sentFollowRequests,
    List<String>? blockedUsers,
    Map<String, dynamic>? privacySettings,
    Map<String, dynamic>? appointmentSettings,
    DateTime? createdAt,
    DateTime? lastSeen,
    String? timezone,
    String? language,
    bool? emailVerified,
    bool? disabled,
    String? accountType,
    Map<String, dynamic>? business,
    List<ServiceModel>? services,
    bool? onboarded,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      socialMediaLinks: socialMediaLinks ?? this.socialMediaLinks,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      followRequests: followRequests ?? this.followRequests,
      sentFollowRequests: sentFollowRequests ?? this.sentFollowRequests,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      privacySettings: privacySettings ?? this.privacySettings,
      appointmentSettings: appointmentSettings ?? this.appointmentSettings,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      timezone: timezone ?? this.timezone,
      language: language ?? this.language,
      emailVerified: emailVerified ?? this.emailVerified,
      disabled: disabled ?? this.disabled,
      accountType: accountType ?? this.accountType,
      business: business ?? this.business,
      services: services ?? this.services,
      onboarded: onboarded ?? this.onboarded,
    );
  }

  // Yardımcı metodlar
  bool get isBusiness => accountType == 'business';
  String get category => business['category']?.toString() ?? '';
  String get phone => business['phone']?.toString() ?? '';
  String get address => business['address']?.toString() ?? '';
  bool get isPrivateProfile => appointmentSettings['isPrivateProfile'] ?? false;
  bool get autoAcceptAppointments =>
      appointmentSettings['autoAcceptAppointments'] ?? false;
  List<int> get availableDays => List<int>.from(
      appointmentSettings['availableDays'] ?? [1, 2, 3, 4, 5, 6, 7]);
  Map<String, String> get availableHours =>
      Map<String, String>.from(appointmentSettings['availableHours'] ??
          {'start': '09:00', 'end': '18:00'});
  int get maxAppointmentsPerDay =>
      appointmentSettings['maxAppointmentsPerDay'] ?? 5;
  int get minNoticeHours => appointmentSettings['minNoticeHours'] ?? 2;
  List<String> get blockedDates =>
      List<String>.from(appointmentSettings['blockedDates'] ?? []);
  Map<String, List<String>> get blockedTimeSlots {
    final slots = appointmentSettings['blockedTimeSlots'] ?? {};
    return Map<String, List<String>>.from(
      slots.map((key, value) =>
          MapEntry(key.toString(), List<String>.from(value ?? []))),
    );
  }

  // Belirli bir tarih ve saatin kapalı olup olmadığını kontrol et
  bool isTimeSlotBlocked(DateTime dateTime) {
    final dateStr =
        '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    final blockedSlots = blockedTimeSlots[dateStr] ?? [];
    return blockedSlots.contains(timeStr);
  }
}
