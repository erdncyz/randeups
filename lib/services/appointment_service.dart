import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/appointment_model.dart';
import '../models/notification_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class AppointmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();

  // Create new appointment
  Future<AppointmentModel> createAppointment({
    required String receiverId,
    required String title,
    required String description,
    required DateTime dateTime,
    required String location,
    String? message,
    bool isReminderSet = false,
    DateTime? reminderTime,
    int? durationMinutes,
  }) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Check if receiver has auto-accept enabled BEFORE creating appointment
      print('🔍 Alıcı profili çekiliyor: $receiverId');
      final receiverProfile = await _authService.getUserProfile(receiverId);
      print('👤 Alıcı: ${receiverProfile.displayName}');
      print('⚙️ appointmentSettings: ${receiverProfile.appointmentSettings}');
      final shouldAutoAccept = receiverProfile.autoAcceptAppointments;

      print('🔍 Auto-accept ayarı: $shouldAutoAccept');

      final appointmentId = _uuid.v4();
      // Initially set to auto-accept if enabled
      // We'll check the limit after creation to handle race conditions
      final willAutoAccept = shouldAutoAccept;

      final appointment = AppointmentModel(
        id: appointmentId,
        senderId: currentUser,
        receiverId: receiverId,
        title: title,
        description: description,
        dateTime: dateTime,
        location: location,
        message: message,
        isReminderSet: isReminderSet,
        reminderTime: reminderTime,
        durationMinutes: durationMinutes,
        createdAt: DateTime.now(),
        // Set status based on auto-accept setting and conflict check
        status: willAutoAccept
            ? AppointmentStatus.accepted
            : AppointmentStatus.pending,
        acceptedAt: willAutoAccept ? DateTime.now() : null,
      );

      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .set(appointment.toMap());

      print('✅ Randevu Firebase\'e kaydedildi: $appointmentId');
      print('📤 Gönderen: $currentUser, Alıcı: $receiverId');
      print('📊 Durum: ${appointment.status}');

      // Check daily limit AFTER creation to handle race conditions
      bool hasReachedDailyLimit = false;
      if (willAutoAccept) {
        try {
          print('📊 Günlük randevu limiti kontrol ediliyor...');

          // Count accepted appointments for this receiver on this day
          final startOfDay =
              DateTime(dateTime.year, dateTime.month, dateTime.day);
          final endOfDay = startOfDay.add(const Duration(days: 1));

          // Query only accepted appointments for the receiver
          final acceptedAppointmentsQuery = await _firestore
              .collection('appointments')
              .where('receiverId', isEqualTo: receiverId)
              .where('status',
                  isEqualTo:
                      AppointmentStatus.accepted.toString().split('.').last)
              .get();

          // Filter by date in memory (to avoid complex index)
          print('   Tarih aralığı: $startOfDay - $endOfDay');
          print(
              '   Toplam kabul edilmiş randevu: ${acceptedAppointmentsQuery.docs.length}');

          final acceptedAppointments = acceptedAppointmentsQuery.docs
              .map((doc) {
                try {
                  return AppointmentModel.fromMap(doc.data());
                } catch (e) {
                  return null;
                }
              })
              .where((apt) => apt != null)
              .cast<AppointmentModel>()
              .toList();

          final acceptedOnDay = acceptedAppointments.where((apt) {
            final isInRange = apt.dateTime
                    .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
                apt.dateTime.isBefore(endOfDay);
            if (isInRange) {
              print('   ✅ Bugünkü randevu: ${apt.title} - ${apt.dateTime}');
            }
            return isInRange;
          }).length;

          print('   Bugünkü kabul edilmiş randevu sayısı: $acceptedOnDay');
          print('   Maksimum limit: ${receiverProfile.maxAppointmentsPerDay}');

          // Check if limit exceeded (> not >=, because we just created one)
          if (acceptedOnDay > receiverProfile.maxAppointmentsPerDay) {
            print('⚠️ Günlük randevu limiti doldu! Otomatik reddediliyor...');
            hasReachedDailyLimit = true;

            // Automatically reject the appointment
            await _firestore
                .collection('appointments')
                .doc(appointmentId)
                .update({
              'status': AppointmentStatus.rejected.toString().split('.').last,
              'rejectedAt': Timestamp.fromDate(DateTime.now()),
            });
            print('✅ Randevu otomatik olarak reddedildi');

            // Send rejection notification to sender
            try {
              final currentUserData =
                  await _authService.getUserData(currentUser);
              await _notificationService.createNotification(
                userId: currentUser,
                title: 'Randevu Reddedildi',
                message:
                    '${receiverProfile.displayName} randevunuzu reddetti. (Günlük randevu limiti doldu)',
                type: NotificationType.appointmentRejected,
                senderId: receiverId,
                appointmentId: appointmentId,
              );
            } catch (e) {
              print('Bildirim gönderilemedi: $e');
            }
          }
        } catch (e) {
          print('⚠️ Günlük limit kontrolü hatası: $e');
          print('⚠️ Hata detayı: ${e.toString()}');
          // If check fails, keep as accepted (better UX)
        }
      }

      final finalWillAutoAccept = willAutoAccept && !hasReachedDailyLimit;

      if (finalWillAutoAccept) {
        // Auto-accepted - send acceptance notifications
        try {
          print('✅ Randevu otomatik olarak kabul edildi');

          // Send acceptance notification to sender
          final currentUserData = await _authService.getUserData(currentUser);
          if (currentUserData != null) {
            await _notificationService.createAppointmentAcceptedNotification(
              senderId: currentUser,
              receiverName: receiverProfile.displayName,
              appointmentTitle: title,
              appointmentId: appointmentId,
            );
          }

          // Send notification to receiver about new accepted appointment
          await _notificationService.createNotification(
            userId: receiverId,
            title: 'Yeni Randevu',
            message:
                '${currentUserData?.displayName ?? "Bir kullanıcı"} ile randevunuz otomatik olarak kabul edildi.',
            type: NotificationType.appointmentAccepted,
            appointmentId: appointmentId,
          );

          // Auto-reject pending appointments if daily limit reached
          await _autoRejectPendingAppointmentsIfLimitReached(
              receiverId, dateTime);
        } catch (e) {
          print('❌ Bildirim gönderilemedi: $e');
        }
      } else {
        // Send regular request notification
        try {
          final currentUserData = await _authService.getUserData(currentUser);
          if (currentUserData != null) {
            // Add info about why it wasn't auto-accepted
            String notificationMessage =
                '${currentUserData.displayName} size "$title" randevusu için talep gönderdi.';
            if (shouldAutoAccept && hasReachedDailyLimit) {
              notificationMessage +=
                  ' (Günlük randevu limiti dolduğu için manuel onay gerekiyor)';
            }

            await _notificationService.createNotification(
              userId: receiverId,
              title: 'Yeni Randevu Talebi',
              message: notificationMessage,
              type: NotificationType.appointmentRequest,
              senderId: currentUser,
              appointmentId: appointmentId,
            );
          }
        } catch (e) {
          print('Bildirim gönderilemedi: $e');
        }
      }

      return appointment;
    } catch (e) {
      print('❌ Randevu oluşturma hatası: $e');
      print('❌ Hata detayı: ${e.toString()}');
      throw Exception('Randevu oluşturulamadı: $e');
    }
  }

  // Accept appointment
  Future<void> acceptAppointment(String appointmentId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Kabul edilecek randevuyu al
      final appointmentToAccept = await getAppointmentById(appointmentId);
      if (appointmentToAccept == null) {
        throw Exception('Randevu bulunamadı');
      }

      print('🔍 Randevu kabul ediliyor: ${appointmentToAccept.title}');
      print('📅 Tarih: ${appointmentToAccept.dateTime}');
      print('👤 Alıcı: ${appointmentToAccept.receiverId}');

      // Get user's appointment settings for daily limit
      final userProfile = await _authService.getUserProfile(currentUser);
      final maxAppointmentsPerDay = userProfile.maxAppointmentsPerDay;

      // Çakışma kontrolü - Direkt Firebase'den kabul edilmiş randevuları sorgula
      final acceptedAppointmentsQuery = await _firestore
          .collection('appointments')
          .where('receiverId', isEqualTo: currentUser)
          .where('status',
              isEqualTo: AppointmentStatus.accepted.toString().split('.').last)
          .get();

      print(
          '📊 Kabul edilmiş randevu sayısı: ${acceptedAppointmentsQuery.docs.length}');

      // Check daily limit
      final startOfDay = DateTime(appointmentToAccept.dateTime.year,
          appointmentToAccept.dateTime.month, appointmentToAccept.dateTime.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      int acceptedOnSameDay = 0;
      for (var doc in acceptedAppointmentsQuery.docs) {
        final appointment = AppointmentModel.fromMap(doc.data());
        if (appointment.dateTime
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            appointment.dateTime.isBefore(endOfDay)) {
          acceptedOnSameDay++;
        }
      }

      print('📊 Aynı gün kabul edilmiş randevu: $acceptedOnSameDay');
      print('📊 Maksimum limit: $maxAppointmentsPerDay');

      if (acceptedOnSameDay >= maxAppointmentsPerDay) {
        print('⚠️ Günlük limit doldu! Randevu otomatik reddediliyor...');

        // Automatically reject the appointment
        await _firestore.collection('appointments').doc(appointmentId).update({
          'status': AppointmentStatus.rejected.toString().split('.').last,
          'rejectedAt': Timestamp.fromDate(DateTime.now()),
        });

        // Send notification to sender
        try {
          final currentUserData = await _authService.getUserData(currentUser);
          if (currentUserData != null) {
            await _notificationService.createNotification(
              userId: appointmentToAccept.senderId,
              title: 'Randevu Reddedildi',
              message:
                  '${currentUserData.displayName} randevunuzu reddetti. (Günlük randevu limiti doldu)',
              type: NotificationType.appointmentRejected,
              senderId: currentUser,
              appointmentId: appointmentId,
            );
          }
        } catch (e) {
          print('Bildirim gönderilemedi: $e');
        }

        throw Exception(
            'Günlük randevu limitine ulaştınız ($maxAppointmentsPerDay randevu). Randevu otomatik olarak reddedildi.');
      }

      final conflictingAppointments = <AppointmentModel>[];

      for (var doc in acceptedAppointmentsQuery.docs) {
        final appointment = AppointmentModel.fromMap(doc.data());

        // Kendisi hariç
        if (appointment.id == appointmentId) continue;

        // Zaman farkı 30 dakikadan az mı?
        final diff = appointment.dateTime
            .difference(appointmentToAccept.dateTime)
            .inMinutes
            .abs();

        print('⏰ Kontrol edilen randevu: ${appointment.title}');
        print('   Tarih: ${appointment.dateTime}');
        print('   Fark: $diff dakika');

        if (diff < 30) {
          print('❌ ÇAKIŞMA TESPİT EDİLDİ!');
          conflictingAppointments.add(appointment);
        }
      }

      if (conflictingAppointments.isNotEmpty) {
        final conflicting = conflictingAppointments.first;
        throw Exception('Bu saatte zaten kabul edilmiş bir randevunuz var.\n'
            'Çakışan randevu: ${conflicting.title} (${conflicting.dateTime.hour}:${conflicting.dateTime.minute.toString().padLeft(2, '0')})');
      }

      print('✅ Çakışma yok, randevu kabul ediliyor...');

      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': AppointmentStatus.accepted.toString().split('.').last,
        'acceptedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Send notification to sender
      try {
        final currentUser = await _getCurrentUserId();
        if (currentUser != null) {
          final currentUserData = await _authService.getUserData(currentUser);
          if (currentUserData != null) {
            final appointment = await getAppointmentById(appointmentId);
            if (appointment != null) {
              await _notificationService.createAppointmentAcceptedNotification(
                senderId: appointment.senderId,
                receiverName: currentUserData.displayName,
                appointmentTitle: appointment.title,
                appointmentId: appointmentId,
              );
            }
          }
        }
      } catch (e) {
        // Notification error shouldn't break the appointment acceptance
        print('Bildirim gönderilemedi: $e');
      }

      // Auto-reject pending appointments if daily limit reached
      await _autoRejectPendingAppointmentsIfLimitReached(
          currentUser, appointmentToAccept.dateTime);
    } catch (e) {
      throw Exception('Randevu kabul edilemedi: $e');
    }
  }

  // Reject appointment
  Future<void> rejectAppointment(String appointmentId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': AppointmentStatus.rejected.toString().split('.').last,
        'rejectedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Send notification to sender
      try {
        final currentUser = await _getCurrentUserId();
        if (currentUser != null) {
          final currentUserData = await _authService.getUserData(currentUser);
          if (currentUserData != null) {
            final appointment = await getAppointmentById(appointmentId);
            if (appointment != null) {
              await _notificationService.createAppointmentRejectedNotification(
                senderId: appointment.senderId,
                receiverName: currentUserData.displayName,
                appointmentTitle: appointment.title,
                appointmentId: appointmentId,
              );
            }
          }
        }
      } catch (e) {
        // Notification error shouldn't break the appointment rejection
        print('Bildirim gönderilemedi: $e');
      }
    } catch (e) {
      throw Exception('Randevu reddedilemedi: $e');
    }
  }

  // Cancel appointment
  Future<void> cancelAppointment(String appointmentId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': AppointmentStatus.cancelled.toString().split('.').last,
      });

      // Send notification to other user
      try {
        final currentUser = await _getCurrentUserId();
        if (currentUser != null) {
          final currentUserData = await _authService.getUserData(currentUser);
          if (currentUserData != null) {
            final appointment = await getAppointmentById(appointmentId);
            if (appointment != null) {
              final otherUserId = appointment.senderId == currentUser
                  ? appointment.receiverId
                  : appointment.senderId;
              await _notificationService.createAppointmentCancelledNotification(
                otherUserId: otherUserId,
                cancellerName: currentUserData.displayName,
                appointmentTitle: appointment.title,
                appointmentId: appointmentId,
              );
            }
          }
        }
      } catch (e) {
        // Notification error shouldn't break the appointment cancellation
        print('Bildirim gönderilemedi: $e');
      }
    } catch (e) {
      throw Exception('Randevu iptal edilemedi: $e');
    }
  }

  // Complete appointment
  Future<void> completeAppointment(String appointmentId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': AppointmentStatus.completed.toString().split('.').last,
      });
    } catch (e) {
      throw Exception('Randevu tamamlanamadı: $e');
    }
  }

  // Delete appointment
  Future<void> deleteAppointment(String appointmentId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      // Soft delete: Add user to deletedBy array
      await _firestore.collection('appointments').doc(appointmentId).update({
        'deletedBy': FieldValue.arrayUnion([currentUser]),
      });
    } catch (e) {
      throw Exception('Randevu silinemedi: $e');
    }
  }

  // Get user's sent appointments
  Future<List<AppointmentModel>> getSentAppointments() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('appointments')
          .where('senderId', isEqualTo: currentUser)
          .get();

      final appointments = querySnapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data()))
          .toList();

      // Sort in memory
      appointments.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return appointments;
    } catch (e) {
      throw Exception('Gönderilen randevular yüklenemedi: $e');
    }
  }

  // Get user's received appointments
  Future<List<AppointmentModel>> getReceivedAppointments() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('appointments')
          .where('receiverId', isEqualTo: currentUser)
          .get();

      final appointments = querySnapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data()))
          .toList();

      // Sort in memory
      appointments.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return appointments;
    } catch (e) {
      throw Exception('Alınan randevular yüklenemedi: $e');
    }
  }

  // Get all user's appointments (sent + received)
  Future<List<AppointmentModel>> getAllAppointments(
      {bool includeDeleted = false}) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      print('🔍 Randevular sorgulanıyor - Kullanıcı: $currentUser');

      // Get sent appointments without orderBy to avoid index requirement
      final querySnapshot = await _firestore
          .collection('appointments')
          .where('senderId', isEqualTo: currentUser)
          .get();

      print('📤 Gönderilen randevular: ${querySnapshot.docs.length} adet');

      // Get received appointments without orderBy to avoid index requirement
      final receivedQuerySnapshot = await _firestore
          .collection('appointments')
          .where('receiverId', isEqualTo: currentUser)
          .get();

      print('📥 Alınan randevular: ${receivedQuerySnapshot.docs.length} adet');

      final allAppointments = <AppointmentModel>[];
      allAppointments.addAll(querySnapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data())));
      allAppointments.addAll(receivedQuerySnapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data())));

      // Filter based on includeDeleted flag
      final filteredAppointments = includeDeleted
          ? allAppointments
          : allAppointments
              .where(
                  (appointment) => !appointment.deletedBy.contains(currentUser))
              .toList();

      // Sort by createdAt descending in memory
      filteredAppointments.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      print(
          '📊 Toplam randevu: ${filteredAppointments.length} adet (${allAppointments.length - filteredAppointments.length} silindi/gizlendi)');

      return filteredAppointments;
    } catch (e) {
      print('❌ Randevular yüklenirken hata: $e');
      throw Exception('Randevular yüklenemedi: $e');
    }
  }

  // Get pending appointments (for notifications)
  Future<List<AppointmentModel>> getPendingAppointments() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final querySnapshot = await _firestore
          .collection('appointments')
          .where('receiverId', isEqualTo: currentUser)
          .where('status',
              isEqualTo: AppointmentStatus.pending.toString().split('.').last)
          .get();

      final appointments = querySnapshot.docs
          .map((doc) => AppointmentModel.fromMap(doc.data()))
          .toList();

      // Sort in memory
      appointments.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return appointments;
    } catch (e) {
      throw Exception('Bekleyen randevular yüklenemedi: $e');
    }
  }

  // Get appointments for specific date (old method for backward compatibility)
  Future<List<AppointmentModel>> getAppointmentsForDate(DateTime date) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // Get all appointments and filter in memory to avoid complex index requirements
      final allAppointments = await getAllAppointments();

      // Filter by date and status
      final filteredAppointments = allAppointments.where((appointment) {
        final isInDateRange = appointment.dateTime
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            appointment.dateTime.isBefore(endOfDay);
        final isAcceptedOrCompleted =
            appointment.status == AppointmentStatus.accepted ||
                appointment.status == AppointmentStatus.completed;
        return isInDateRange && isAcceptedOrCompleted;
      }).toList();

      // Sort by dateTime
      filteredAppointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));

      return filteredAppointments;
    } catch (e) {
      throw Exception('Tarih randevuları yüklenemedi: $e');
    }
  }

  // Get upcoming appointments
  Future<List<AppointmentModel>> getUpcomingAppointments() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final now = DateTime.now();

      // Get all appointments and filter in memory
      final allAppointments = await getAllAppointments();

      // Filter upcoming accepted appointments
      final upcomingAppointments = allAppointments.where((appointment) {
        return appointment.dateTime.isAfter(now) &&
            appointment.status == AppointmentStatus.accepted;
      }).toList();

      // Sort by dateTime and limit to 10
      upcomingAppointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      return upcomingAppointments.take(10).toList();
    } catch (e) {
      throw Exception('Yaklaşan randevular yüklenemedi: $e');
    }
  }

  // Get appointment by ID
  Future<AppointmentModel?> getAppointmentById(String appointmentId) async {
    try {
      final doc =
          await _firestore.collection('appointments').doc(appointmentId).get();

      if (doc.exists) {
        return AppointmentModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Randevu bulunamadı: $e');
    }
  }

  // Check if user can create appointment with target user
  Future<Map<String, dynamic>> canCreateAppointment({
    required String receiverId,
    required DateTime dateTime,
  }) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        return {'canCreate': false, 'reason': 'Kullanıcı girişi yapılmamış'};
      }

      // Get receiver's appointment settings
      final receiver = await _authService.getUserProfile(receiverId);

      // Check if date is blocked
      final dateStr =
          '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
      if (receiver.blockedDates.contains(dateStr)) {
        return {
          'canCreate': false,
          'reason': 'Bu gün randevu alınmıyor (Kapalı gün)'
        };
      }

      // Check if time slot is blocked
      if (receiver.isTimeSlotBlocked(dateTime)) {
        return {
          'canCreate': false,
          'reason': 'Bu saat randevu alınmıyor (Kapalı saat)'
        };
      }

      // Check appointment request permissions
      final whoCanSendAppointment =
          receiver.privacySettings['whoCanSendAppointment'] ?? 'everyone';

      if (whoCanSendAppointment == 'nobody') {
        return {
          'canCreate': false,
          'reason': 'Bu kullanıcı randevu isteklerini kabul etmiyor'
        };
      } else if (whoCanSendAppointment == 'followers') {
        final isFollowing = await _authService.isFollowingUser(receiverId);
        if (!isFollowing) {
          return {
            'canCreate': false,
            'reason':
                'Bu kullanıcıya randevu isteği göndermek için takip etmeniz gerekiyor',
            'requiresFollow': true
          };
        }
      }

      // Check if receiver is private profile
      if (receiver.isPrivateProfile) {
        // Check if sender is following receiver
        final isFollowing = await _authService.isFollowingUser(receiverId);
        if (!isFollowing) {
          return {
            'canCreate': false,
            'reason':
                'Bu kullanıcıya randevu talebinde bulunmak için takip etmeniz gerekiyor',
            'requiresFollow': true
          };
        }
      }

      // Check available days
      final dayOfWeek = dateTime.weekday;
      if (!receiver.availableDays.contains(dayOfWeek)) {
        return {'canCreate': false, 'reason': 'Bu gün randevu alınmıyor'};
      }

      // Check available hours
      final timeString =
          '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      final startTime = receiver.availableHours['start'] ?? '09:00';
      final endTime = receiver.availableHours['end'] ?? '18:00';

      if (timeString.compareTo(startTime) < 0 ||
          timeString.compareTo(endTime) > 0) {
        return {
          'canCreate': false,
          'reason':
              'Bu saat aralığında randevu alınmıyor ($startTime - $endTime)'
        };
      }

      // Check minimum notice hours
      final hoursUntilAppointment = dateTime.difference(DateTime.now()).inHours;
      if (hoursUntilAppointment < receiver.minNoticeHours) {
        return {
          'canCreate': false,
          'reason':
              'En az ${receiver.minNoticeHours} saat önceden randevu alınmalı'
        };
      }

      // Check if receiver has too many appointments on that day
      final appointmentsOnDay =
          await getAppointmentsForDateWithUserId(receiverId, dateTime);
      if (appointmentsOnDay.length >= receiver.maxAppointmentsPerDay) {
        return {
          'canCreate': false,
          'reason': 'Bu gün için maksimum randevu sayısına ulaşıldı'
        };
      }

      // Check if there's already a pending appointment
      final hasPendingAppointment = await _checkPendingAppointment(receiverId);
      if (!hasPendingAppointment) {
        return {
          'canCreate': false,
          'reason': 'Bu kullanıcıya zaten bekleyen bir randevu talebiniz var'
        };
      }

      return {'canCreate': true};
    } catch (e) {
      return {
        'canCreate': false,
        'reason': 'Kontrol sırasında hata oluştu: $e'
      };
    }
  }

  // Get appointments for a specific date (new method with userId parameter)
  Future<List<AppointmentModel>> getAppointmentsForDateWithUserId(
      String userId, DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      print('🔍 Kullanıcı randevuları sorgulanıyor: $userId, Tarih: $date');

      // Get appointments where user is receiver
      final receiverQuery = await _firestore
          .collection('appointments')
          .where('receiverId', isEqualTo: userId)
          .get();

      // Get appointments where user is sender
      final senderQuery = await _firestore
          .collection('appointments')
          .where('senderId', isEqualTo: userId)
          .get();

      print(
          '📊 Alıcı olarak: ${receiverQuery.docs.length}, Gönderen olarak: ${senderQuery.docs.length}');

      // Combine both lists
      final allDocs = [...receiverQuery.docs, ...senderQuery.docs];

      final appointments = allDocs
          .map((doc) => AppointmentModel.fromMap(doc.data()))
          .where((appointment) {
        final isInDateRange = appointment.dateTime
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            appointment.dateTime.isBefore(endOfDay);
        final isPendingOrAccepted =
            appointment.status == AppointmentStatus.pending ||
                appointment.status == AppointmentStatus.accepted;

        if (isInDateRange && isPendingOrAccepted) {
          print(
              '✅ Randevu bulundu: ${appointment.title}, Saat: ${appointment.dateTime}, Durum: ${appointment.status}');
        }

        return isInDateRange && isPendingOrAccepted;
      }).toList();

      print('📊 Toplam filtrelenmiş randevu sayısı: ${appointments.length}');

      return appointments;
    } catch (e) {
      print('❌ Randevular yüklenirken hata: $e');
      // Hata durumunda boş liste döndür, exception fırlatma
      return [];
    }
  }

  // Check if there's already a pending appointment between users
  Future<bool> _checkPendingAppointment(String targetUserId) async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) return false;

      final querySnapshot = await _firestore
          .collection('appointments')
          .where('senderId', isEqualTo: currentUser)
          .where('receiverId', isEqualTo: targetUserId)
          .where('status',
              isEqualTo: AppointmentStatus.pending.toString().split('.').last)
          .get();

      return querySnapshot.docs.isEmpty;
    } catch (e) {
      return false;
    }
  }

  // Get user's appointment availability for a date range
  Future<Map<String, dynamic>> getUserAvailability({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final user = await _authService.getUserProfile(userId);
      final availability = <String, Map<String, dynamic>>{};

      for (DateTime date = startDate;
          date.isBefore(endDate.add(const Duration(days: 1)));
          date = date.add(const Duration(days: 1))) {
        final dayOfWeek = date.weekday;
        final isAvailableDay = user.availableDays.contains(dayOfWeek);

        if (isAvailableDay) {
          final appointmentsOnDay =
              await getAppointmentsForDateWithUserId(userId, date);
          final availableSlots =
              user.maxAppointmentsPerDay - appointmentsOnDay.length;

          availability[date.toIso8601String().split('T')[0]] = {
            'isAvailable': true,
            'availableSlots': availableSlots,
            'startTime': user.availableHours['start'],
            'endTime': user.availableHours['end'],
            'appointments': appointmentsOnDay.map((a) => a.toMap()).toList(),
          };
        } else {
          availability[date.toIso8601String().split('T')[0]] = {
            'isAvailable': false,
            'reason': 'Bu gün randevu alınmıyor',
          };
        }
      }

      return availability;
    } catch (e) {
      throw Exception('Müsaitlik durumu yüklenemedi: $e');
    }
  }

  // Get appointment statistics
  Future<Map<String, int>> getAppointmentStats() async {
    try {
      final currentUser = await _getCurrentUserId();
      if (currentUser == null) {
        throw Exception('Kullanıcı girişi yapılmamış');
      }

      final allAppointments = await getAllAppointments();

      int total = allAppointments.length;
      int pending = allAppointments
          .where((a) => a.status == AppointmentStatus.pending)
          .length;
      int accepted = allAppointments
          .where((a) => a.status == AppointmentStatus.accepted)
          .length;
      int completed = allAppointments
          .where((a) => a.status == AppointmentStatus.completed)
          .length;
      int cancelled = allAppointments
          .where((a) => a.status == AppointmentStatus.cancelled)
          .length;

      return {
        'total': total,
        'pending': pending,
        'accepted': accepted,
        'completed': completed,
        'cancelled': cancelled,
      };
    } catch (e) {
      throw Exception('Randevu istatistikleri yüklenemedi: $e');
    }
  }

  // Auto-reject pending appointments if daily limit reached
  Future<void> _autoRejectPendingAppointmentsIfLimitReached(
      String receiverId, DateTime appointmentDate) async {
    try {
      print('🔍 Günlük limit kontrolü yapılıyor...');

      // Get receiver's profile for daily limit
      final receiverProfile = await _authService.getUserProfile(receiverId);
      final maxAppointmentsPerDay = receiverProfile.maxAppointmentsPerDay;

      // Count accepted appointments for this day
      final startOfDay = DateTime(
          appointmentDate.year, appointmentDate.month, appointmentDate.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final acceptedAppointmentsQuery = await _firestore
          .collection('appointments')
          .where('receiverId', isEqualTo: receiverId)
          .where('status',
              isEqualTo: AppointmentStatus.accepted.toString().split('.').last)
          .get();

      final acceptedAppointments = acceptedAppointmentsQuery.docs
          .map((doc) {
            try {
              return AppointmentModel.fromMap(doc.data());
            } catch (e) {
              return null;
            }
          })
          .where((apt) => apt != null)
          .cast<AppointmentModel>()
          .toList();

      final acceptedOnDay = acceptedAppointments.where((apt) {
        return apt.dateTime
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            apt.dateTime.isBefore(endOfDay);
      }).length;

      print('📊 Bugünkü kabul edilmiş randevu: $acceptedOnDay');
      print('📊 Maksimum limit: $maxAppointmentsPerDay');

      // If limit reached, auto-reject all pending appointments for that day
      if (acceptedOnDay >= maxAppointmentsPerDay) {
        print('⚠️ Günlük limit doldu! Bekleyen randevular reddediliyor...');

        // Query pending appointments for the same day
        final pendingAppointmentsQuery = await _firestore
            .collection('appointments')
            .where('receiverId', isEqualTo: receiverId)
            .where('status',
                isEqualTo: AppointmentStatus.pending.toString().split('.').last)
            .get();

        final pendingAppointments = pendingAppointmentsQuery.docs
            .map((doc) {
              try {
                return AppointmentModel.fromMap(doc.data());
              } catch (e) {
                return null;
              }
            })
            .where((apt) => apt != null)
            .cast<AppointmentModel>()
            .toList();

        // Filter pending appointments for the same day
        final pendingOnDay = pendingAppointments.where((apt) {
          return apt.dateTime
                  .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
              apt.dateTime.isBefore(endOfDay);
        }).toList();

        print(
            '📋 Reddedilecek bekleyen randevu sayısı: ${pendingOnDay.length}');

        // Batch reject all pending appointments
        for (var appointment in pendingOnDay) {
          try {
            await _firestore
                .collection('appointments')
                .doc(appointment.id)
                .update({
              'status': AppointmentStatus.rejected.toString().split('.').last,
              'rejectedAt': Timestamp.fromDate(DateTime.now()),
            });

            print('✅ Randevu reddedildi: ${appointment.title}');

            // Send rejection notification to sender
            final receiverData = await _authService.getUserData(receiverId);
            if (receiverData != null) {
              await _notificationService.createNotification(
                userId: appointment.senderId,
                title: 'Randevu Reddedildi',
                message:
                    '${receiverData.displayName} randevunuzu reddetti. (Günlük randevu limiti doldu)',
                type: NotificationType.appointmentRejected,
                senderId: receiverId,
                appointmentId: appointment.id,
              );
            }
          } catch (e) {
            print('❌ Randevu reddedilemedi: ${appointment.id}, Hata: $e');
          }
        }

        print('✅ Tüm bekleyen randevular otomatik olarak reddedildi');
      } else {
        print('✅ Günlük limit dolmadı, bekleyen randevular korunuyor');
      }
    } catch (e) {
      print('⚠️ Auto-reject kontrolü hatası: $e');
      // Don't throw, just log the error
    }
  }

  // Helper method to get current user ID
  Future<String?> _getCurrentUserId() async {
    return _authService.currentUser?.uid;
  }
}
