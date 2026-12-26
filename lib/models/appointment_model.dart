import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus {
  pending,
  accepted,
  rejected,
  cancelled,
  completed,
  followRequestRequired // Takip isteği gerekli
}

class AppointmentModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String title;
  final String description;
  final DateTime dateTime;
  final String location;
  final AppointmentStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? rejectedAt;
  final String? message;
  final bool isReminderSet;
  final DateTime? reminderTime;
  final bool requiresFollowRequest; // Takip isteği gerekli mi?
  final List<String> deletedBy; // Randevuyu silen kullanıcıların ID'leri
  final int? durationMinutes; // Randevu süresi (dakika)
  final num? price; // İşletme hizmet ücreti

  AppointmentModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.location,
    this.status = AppointmentStatus.pending,
    required this.createdAt,
    this.acceptedAt,
    this.rejectedAt,
    this.message,
    this.isReminderSet = false,
    this.reminderTime,
    this.requiresFollowRequest = false,
    this.deletedBy = const [],
    this.durationMinutes,
    this.price,
  });

  int get duration => durationMinutes ?? 60;
  DateTime get endTime => dateTime.add(Duration(minutes: duration));
  bool get isPast => endTime.isBefore(DateTime.now());
  bool overlaps(DateTime start, DateTime end) =>
      start.isBefore(endTime) && end.isAfter(dateTime);

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      location: map['location'] ?? '',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.toString() == 'AppointmentStatus.${map['status']}',
        orElse: () => AppointmentStatus.pending,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      acceptedAt: map['acceptedAt'] != null
          ? (map['acceptedAt'] as Timestamp).toDate()
          : null,
      rejectedAt: map['rejectedAt'] != null
          ? (map['rejectedAt'] as Timestamp).toDate()
          : null,
      message: map['message'],
      isReminderSet: map['isReminderSet'] ?? false,
      reminderTime: map['reminderTime'] != null
          ? (map['reminderTime'] as Timestamp).toDate()
          : null,
      requiresFollowRequest: map['requiresFollowRequest'] ?? false,
      deletedBy: List<String>.from(map['deletedBy'] ?? []),
      durationMinutes: map['durationMinutes'],
      price: map['price'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'title': title,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'location': location,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'rejectedAt': rejectedAt != null ? Timestamp.fromDate(rejectedAt!) : null,
      'message': message,
      'isReminderSet': isReminderSet,
      'reminderTime':
          reminderTime != null ? Timestamp.fromDate(reminderTime!) : null,
      'requiresFollowRequest': requiresFollowRequest,
      'deletedBy': deletedBy,
      'durationMinutes': durationMinutes,
      'price': price,
    };
  }

  AppointmentModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? title,
    String? description,
    DateTime? dateTime,
    String? location,
    AppointmentStatus? status,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? rejectedAt,
    String? message,
    bool? isReminderSet,
    DateTime? reminderTime,
    bool? requiresFollowRequest,
    List<String>? deletedBy,
    int? durationMinutes,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      message: message ?? this.message,
      isReminderSet: isReminderSet ?? this.isReminderSet,
      reminderTime: reminderTime ?? this.reminderTime,
      requiresFollowRequest:
          requiresFollowRequest ?? this.requiresFollowRequest,
      deletedBy: deletedBy ?? this.deletedBy,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price,
    );
  }
}
