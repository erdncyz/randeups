import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import '../models/user_model.dart';
import '../models/appointment_model.dart';
import '../services/auth_service.dart';
import '../services/appointment_service.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../widgets/mini_calendar_widget.dart';
import '../widgets/profile_image_widget.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;
  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final AppointmentService _appointmentService = AppointmentService();
  UserModel? _user;
  StreamSubscription<UserModel?>? _userSubscription;
  bool _isLoading = true;
  bool _isFollowing = false;
  bool _isOwnProfile = false;
  bool _hasFollowRequestSent = false;
  DateTime _selectedMonth = DateTime.now();
  Map<int, List<AppointmentModel>> _appointmentsByDay = {};

  // Clean Google photo URL
  String? _cleanPhotoUrl(String? photoUrl) {
    if (photoUrl == null || photoUrl.isEmpty) return null;

    try {
      final uri = Uri.parse(photoUrl);
      if (uri.host.contains('googleusercontent.com')) {
        // Remove all size parameters
        String cleanUrl = photoUrl;
        if (cleanUrl.contains('=')) {
          cleanUrl = cleanUrl.substring(0, cleanUrl.indexOf('='));
        }
        return '$cleanUrl=s400-c';
      }
      return photoUrl;
    } catch (e) {
      return photoUrl;
    }
  }

  @override
  void initState() {
    super.initState();
    _isOwnProfile = widget.userId == null;
    _loadUserProfile();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      final userId = widget.userId ?? _authService.currentUser?.uid;
      if (userId != null) {
        _userSubscription =
            _authService.streamUser(userId).listen((user) async {
          if (!mounted) return;
          setState(() {
            _user = user;
            _isLoading = false;
          });
          if (!_isOwnProfile && user != null) {
            await _checkFollowStatus();
            // Takip ediyorsa veya profil açıksa randevuları yükle
            if (_isFollowing || !user.isPrivateProfile) {
              _loadAppointmentsForMonth();
            }
          } else if (_isOwnProfile) {
            // Kendi profiliyse randevuları yükle
            _loadAppointmentsForMonth();
          }
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkFollowStatus() async {
    if (_user != null && !_isOwnProfile) {
      final isFollowing = await _authService.isFollowingUser(_user!.id);
      final hasFollowRequestSent =
          await _authService.hasFollowRequestSent(_user!.id);
      setState(() {
        _isFollowing = isFollowing;
        _hasFollowRequestSent = hasFollowRequestSent;
      });
    }
  }

  Future<void> _toggleFollow() async {
    if (_user == null) return;
    try {
      if (_isFollowing) {
        await _authService.unfollowUser(_user!.id);
        setState(() => _isFollowing = false);
      } else if (_hasFollowRequestSent) {
        await _authService.cancelFollowRequest(_user!.id);
        setState(() => _hasFollowRequestSent = false);
      } else {
        // Takip izni kontrolü
        final canFollow = await _authService.canSendFollowRequest(_user!.id);
        if (!canFollow) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Bu kullanıcı takip isteklerini kabul etmiyor'),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }

        await _authService.followUser(_user!.id);
        final isFollowing = await _authService.isFollowingUser(_user!.id);
        final hasFollowRequestSent =
            await _authService.hasFollowRequestSent(_user!.id);
        setState(() {
          _isFollowing = isFollowing;
          _hasFollowRequestSent = hasFollowRequestSent;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Hata: ${e.toString()}'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _loadAppointmentsForMonth() async {
    try {
      // Kendi profiliyse kendi ID'sini, değilse görüntülenen kullanıcının ID'sini kullan
      final userId =
          _isOwnProfile ? _authService.currentUser?.uid : widget.userId;

      if (userId == null) return;

      final firstDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
      final lastDay =
          DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

      final appointments = <int, List<AppointmentModel>>{};

      // Seçili ay için randevuları yükle
      for (int day = 1; day <= lastDay.day; day++) {
        final date = DateTime(_selectedMonth.year, _selectedMonth.month, day);
        // Başka kullanıcının randevularını yüklerken özel metodu kullan
        final dayAppointments = _isOwnProfile
            ? await _appointmentService.getAppointmentsForDate(date)
            : await _appointmentService.getAppointmentsForDateWithUserId(
                userId, date);
        if (dayAppointments.isNotEmpty) {
          appointments[day] = dayAppointments;
        }
      }

      // Kendi profiliyse, bugün ve yarın için de randevuları yükle (1 saat içindeki randevular için)
      if (_isOwnProfile) {
        final today = DateTime.now();
        final tomorrow = today.add(Duration(days: 1));

        // Bugünün randevuları (eğer farklı aysa)
        if (today.month != _selectedMonth.month ||
            today.year != _selectedMonth.year) {
          final todayAppointments =
              await _appointmentService.getAppointmentsForDate(today);
          if (todayAppointments.isNotEmpty) {
            appointments[-1] = todayAppointments;
          }
        }

        // Yarının randevuları (eğer farklı aysa)
        if (tomorrow.month != _selectedMonth.month ||
            tomorrow.year != _selectedMonth.year) {
          final tomorrowAppointments =
              await _appointmentService.getAppointmentsForDate(tomorrow);
          if (tomorrowAppointments.isNotEmpty) {
            appointments[-2] = tomorrowAppointments;
          }
        }
      }

      if (mounted) {
        setState(() {
          _appointmentsByDay = appointments;
        });
      }
    } catch (e) {
      print('Randevular yüklenemedi: $e');
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + delta, 1);
    });
    _loadAppointmentsForMonth();
  }

  void _showDayAppointments(int day) {
    final appointments = _appointmentsByDay[day] ?? [];
    final date = DateTime(_selectedMonth.year, _selectedMonth.month, day);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: colors.primary, size: 24),
                const SizedBox(width: AppSpacing.md),
                Text(
                  '${day} ${_getMonthName(_selectedMonth.month)} ${_selectedMonth.year}',
                  style: AppTypography.headingMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (appointments.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      Icon(Icons.event_busy,
                          size: 48, color: colors.textTertiary),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Bu gün için randevu yok',
                        style: AppTypography.bodyLarge
                            .copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...appointments.map((appointment) => Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 50,
                          decoration: BoxDecoration(
                            color:
                                appointment.status == AppointmentStatus.accepted
                                    ? colors.primary
                                    : colors.secondary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appointment.title,
                                style: AppTypography.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: [
                                  Icon(Icons.access_time,
                                      size: 16, color: colors.textSecondary),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    '${appointment.dateTime.hour}:${appointment.dateTime.minute.toString().padLeft(2, '0')}',
                                    style: AppTypography.bodySmall
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Icon(Icons.location_on,
                                      size: 16, color: colors.textSecondary),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      appointment.location,
                                      style: AppTypography.bodySmall.copyWith(
                                          color: colors.textSecondary),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  bool _canSeeAvailability() {
    if (_isOwnProfile || _user == null) return true;

    final whoCanSee =
        _user!.privacySettings['whoCanSeeAvailability'] ?? 'everyone';
    final currentUserId = _authService.currentUser?.uid;

    switch (whoCanSee) {
      case 'everyone':
        return true;
      case 'followers':
        return _isFollowing;
      case 'nobody':
        return false;
      default:
        return true;
    }
  }

  Widget _buildAvailabilityInfo(AppColors colors) {
    // Müsaitlik bilgisini gösterme izni kontrolü
    if (!_canSeeAvailability()) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_outline, color: colors.textTertiary, size: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Müsaitlik bilgisi gizli',
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final availableDays = _user!.availableDays;
    final availableHours = _user!.availableHours;
    final dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.event_available,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Müsaitlik Bilgisi',
                  style: AppTypography.bodyLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Edit butonu sadece kendi profilinde
              if (_isOwnProfile)
                IconButton(
                  icon: Icon(Icons.edit, color: colors.primary, size: 20),
                  onPressed: () {
                    Navigator.pushNamed(context, '/privacy-settings');
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: colors.primary.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(8),
                    minimumSize: const Size(36, 36),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Müsait günler
          if (kIsWeb)
            // Web için: Tek satırda
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 16, color: colors.textSecondary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Müsait Günler: ',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    children: availableDays.map((day) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          dayNames[day - 1],
                          style: AppTypography.labelSmall.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            )
          else
            // iOS ve Android için: İki satırda, daha büyük ve modern
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        size: 16, color: colors.textSecondary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Müsait Günler:',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: availableDays.map((day) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.primary.withValues(alpha: 0.15),
                              colors.primary.withValues(alpha: 0.08),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colors.primary.withValues(alpha: 0.1),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            dayNames[day - 1],
                            style: AppTypography.bodySmall.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.sm),

          // Müsait saatler
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: colors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Müsait Saatler: ',
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              Text(
                '${availableHours['start']} - ${availableHours['end']}',
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtherUserContent(AppColors colors) {
    // Kullanıcı gizli profil mi kontrol et
    final isPrivate = _user!.isPrivateProfile;

    // Takip durumunu kontrol et
    final canViewContent = !isPrivate || _isFollowing;

    if (!canViewContent) {
      // Gizli profil ve takip etmiyor
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock_outline,
                    size: 40, color: colors.textTertiary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Bu Hesap Gizli',
                style: AppTypography.headingMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Bu kullanıcının takvimini ve randevularını görmek için takip edin',
                style: AppTypography.bodyMedium
                    .copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Takip ediyor veya profil açık - sadece müsaitlik bilgisi göster
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Müsaitlik Bilgisi',
            style: AppTypography.headingMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildAvailabilityInfo(colors),
        ],
      ),
    );
  }

  Future<void> _showBlockConfirmationDialog() async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Kullanıcıyı Engelle', style: TextStyle(color: colors.textPrimary)),
        content: Text(
          'Bu kullanıcıyı engellemek istediğinize emin misiniz? Engellenen kullanıcılar sizinle iletişime geçemez ve içeriklerinizi göremez.',
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal', style: TextStyle(color: colors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (_user != null) {
                try {
                  await _authService.blockUser(_user!.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Kullanıcı engellendi')),
                    );
                    Navigator.pop(context); // Go back to previous screen
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata: $e')),
                    );
                  }
                }
              }
            },
            child: Text('Engelle', style: TextStyle(color: colors.error)),
          ),
        ],
      ),
    );
  }

  Future<void> _showReportDialog() async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    final reasonController = TextEditingController();
    String selectedReason = 'spam';

    final reasons = {
      'spam': 'Spam veya Dolandırıcılık',
      'abusive': 'Taciz veya Zorbalık',
      'inappropriate': 'Uygunsuz İçerik',
      'other': 'Diğer',
    };

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Kullanıcıyı Şikayet Et', style: TextStyle(color: colors.textPrimary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedReason,
                  dropdownColor: colors.surfaceVariant,
                  decoration: InputDecoration(
                    labelText: 'Şikayet Nedeni',
                    labelStyle: TextStyle(color: colors.textSecondary),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: colors.border)),
                  ),
                  items: reasons.entries.map((e) {
                    return DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value, style: TextStyle(color: colors.textPrimary)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedReason = value!);
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: reasonController,
                  decoration: InputDecoration(
                    hintText: 'Açıklama (İsteğe bağlı)',
                    hintStyle: TextStyle(color: colors.textTertiary),
                    filled: true,
                    fillColor: colors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  maxLines: 3,
                  style: TextStyle(color: colors.textPrimary),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('İptal', style: TextStyle(color: colors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_user != null) {
                  try {
                    await _authService.reportUser(
                      _user!.id,
                      selectedReason,
                      reasonController.text,
                    );
                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Şikayetiniz alındı. Teşekkür ederiz.'),
                          backgroundColor: colors.success,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Hata: $e')),
                      );
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Gönder'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(child: CircularProgressIndicator(color: colors.primary)),
      );
    }

    if (_user == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Text('Kullanıcı bulunamadı',
              style: AppTypography.bodyLarge
                  .copyWith(color: colors.textSecondary)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _user!.displayName,
          style:
              AppTypography.headingMedium.copyWith(color: colors.textPrimary),
        ),
        actions: [
          if (_isOwnProfile)
            IconButton(
              icon: Icon(Icons.menu, color: colors.textPrimary),
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            )
          else
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: colors.textPrimary),
              onSelected: (value) {
                if (value == 'block') {
                  _showBlockConfirmationDialog();
                } else if (value == 'report') {
                  _showReportDialog();
                }
              },
              itemBuilder: (BuildContext context) => [
                PopupMenuItem<String>(
                  value: 'report',
                  child: Row(
                    children: [
                      Icon(Icons.flag_outlined, color: colors.error),
                      const SizedBox(width: 8),
                      Text('Şikayet Et', style: TextStyle(color: colors.textPrimary)),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'block',
                  child: Row(
                    children: [
                      Icon(Icons.block, color: colors.textSecondary),
                      const SizedBox(width: 8),
                      Text('Engelle', style: TextStyle(color: colors.textPrimary)),
                    ],
                  ),
                ),
              ],
              color: colors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  // Profile Photo
                  GestureDetector(
                    onTap: _isOwnProfile
                        ? () async {
                            await Navigator.pushNamed(context, '/edit-profile');
                            // Profil otomatik güncellenecek çünkü stream kullanıyoruz
                          }
                        : null,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.border, width: 1),
                      ),
                      child: ClipOval(
                        child: _user!.photoURL != null &&
                                _user!.photoURL!.isNotEmpty
                            ? ProfileImageWidget(
                                imageUrl: _cleanPhotoUrl(_user!.photoURL) ??
                                    _user!.photoURL!,
                                fit: BoxFit.cover,
                                width: 90,
                                height: 90,
                                placeholder: Container(
                                  color: colors.surfaceVariant,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: colors.primary,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                                errorWidget: Container(
                                  color: colors.surfaceVariant,
                                  child: Icon(Icons.person,
                                      size: 45, color: colors.textTertiary),
                                ),
                              )
                            : Container(
                                color: colors.surfaceVariant,
                                child: Icon(Icons.person,
                                    size: 45, color: colors.textTertiary),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(width: AppSpacing.xl),

                  // Stats
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn('0', 'Gönderiler', colors),
                        _buildStatColumn(
                            '${_user!.followers.length}', 'Takipçi', colors,
                            onTap: () {
                          Navigator.pushNamed(context, '/followers-following',
                              arguments: {
                                'userId': _user!.id,
                                'initialTab': 0,
                              });
                        }),
                        _buildStatColumn(
                            '${_user!.following.length}', 'Takip', colors,
                            onTap: () {
                          Navigator.pushNamed(context, '/followers-following',
                              arguments: {
                                'userId': _user!.id,
                                'initialTab': 1,
                              });
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Name and Bio
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _user!.displayName,
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (_user!.bio != null && _user!.bio!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _user!.bio!,
                      style: AppTypography.bodyMedium
                          .copyWith(color: colors.textPrimary),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Action Buttons (only for other profiles)
            if (!_isOwnProfile)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: _buildOtherProfileButtons(colors),
              ),

            if (!_isOwnProfile) const SizedBox(height: AppSpacing.lg),

            // Interests
            if (_user!.interests.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'İlgi Alanları',
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: _user!.interests.map((interest) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: colors.border),
                      ),
                      child: Text(
                        interest,
                        style: AppTypography.bodySmall
                            .copyWith(color: colors.textSecondary),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Social Media Links
            if (_user!.socialMediaLinks.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'Sosyal Medya Linkleri',
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: _user!.socialMediaLinks.take(5).map((link) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: GestureDetector(
                        onTap: () {
                          // Open link in browser
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.surfaceVariant,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.border),
                          ),
                          child: Icon(
                            _getSocialMediaIcon(link),
                            size: 20,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Edit Profile Button (for own profile, after social media links)
            if (_isOwnProfile) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: _buildOwnProfileButtons(colors),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Divider
            Divider(height: 1, color: colors.border),

            // Availability Info and Calendar Section
            if (_isOwnProfile) ...[
              // Müsaitlik Bilgisi
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Müsaitlik Bilgisi',
                      style: AppTypography.headingMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildAvailabilityInfo(colors),
                  ],
                ),
              ),

              // Yaklaşan Randevular
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Yaklaşan Randevularım',
                          style: AppTypography.headingMedium.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/appointments'),
                          child: Text(
                            'Tümünü Gör',
                            style: AppTypography.labelMedium.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildUpcomingAppointments(colors),
                  ],
                ),
              ),
            ] else
              _buildOtherUserContent(colors),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String value, String label, AppColors colors,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.headingMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style:
                AppTypography.bodySmall.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnProfileButtons(AppColors colors) {
    return Row(
      children: [
        Expanded(
          child: _buildButton('Profili Düzenle', colors, () async {
            await Navigator.pushNamed(context, '/edit-profile');
            // Profil otomatik güncellenecek çünkü stream kullanıyoruz
          }),
        ),
      ],
    );
  }

  Widget _buildOtherProfileButtons(AppColors colors) {
    return Row(
      children: [
        Expanded(
          child: _buildButton(
            _isFollowing
                ? 'Takip Ediliyor'
                : (_hasFollowRequestSent ? 'İstek Gönderildi' : 'Takip Et'),
            colors,
            _toggleFollow,
            isPrimary: !_isFollowing && !_hasFollowRequestSent,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _buildButton('Mesaj', colors, () async {
            if (_user != null) {
              // Mesaj gönderme izni kontrolü
              final canMessage = await _authService.canSendMessage(_user!.id);
              if (!canMessage) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Bu kullanıcıya mesaj gönderemezsiniz'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
                return;
              }

              if (mounted) {
                Navigator.pushNamed(
                  context,
                  '/chat',
                  arguments: {
                    'userId': _user!.id,
                    'userName': _user!.displayName,
                    'userPhoto': _user!.photoURL,
                  },
                );
              }
            }
          }),
        ),
      ],
    );
  }

  Widget _buildButton(String text, AppColors colors, VoidCallback onPressed,
      {IconData? icon, bool isIconOnly = false, bool isPrimary = false}) {
    return SizedBox(
      height: 32,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? colors.primary : colors.surfaceVariant,
          foregroundColor: isPrimary ? Colors.white : colors.textPrimary,
          elevation: 0,
          padding:
              EdgeInsets.symmetric(horizontal: isIconOnly ? 0 : AppSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: isPrimary ? colors.primary : colors.border),
          ),
        ),
        child: isIconOnly
            ? Icon(icon, size: 18)
            : Text(
                text,
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isPrimary ? Colors.white : colors.textPrimary,
                ),
              ),
      ),
    );
  }

  Widget _buildMiniCalendar(AppColors colors) {
    final now = DateTime.now();
    final firstDayOfMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final lastDayOfMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          // Month/Year Header with navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: colors.textPrimary),
                onPressed: () => _changeMonth(-1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              Text(
                '${_getMonthName(_selectedMonth.month)} ${_selectedMonth.year}',
                style: AppTypography.bodyLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: colors.textPrimary),
                onPressed: () => _changeMonth(1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Weekday Headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
              final isWeekend = index >= 5; // Cumartesi ve Pazar
              return SizedBox(
                width: 36,
                child: Center(
                  child: Text(
                    days[index],
                    style: AppTypography.labelSmall.copyWith(
                      color: isWeekend ? colors.error : colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Calendar Grid
          ...List.generate((daysInMonth + firstWeekday - 1) ~/ 7 + 1,
              (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (dayIndex) {
                  final dayNumber = weekIndex * 7 + dayIndex - firstWeekday + 2;
                  final isValidDay = dayNumber > 0 && dayNumber <= daysInMonth;
                  final isToday = isValidDay &&
                      dayNumber == now.day &&
                      _selectedMonth.month == now.month &&
                      _selectedMonth.year == now.year;
                  final hasAppointments =
                      isValidDay && _appointmentsByDay.containsKey(dayNumber);
                  final isWeekend = dayIndex >= 5; // Cumartesi ve Pazar
                  final appointmentCount = hasAppointments
                      ? _appointmentsByDay[dayNumber]!.length
                      : 0;

                  return SizedBox(
                    width: 36,
                    height: 36,
                    child: isValidDay
                        ? GestureDetector(
                            onTap: () => _showDayAppointments(dayNumber),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? colors.primary
                                        : hasAppointments
                                            ? colors.primary
                                                .withValues(alpha: 0.15)
                                            : isWeekend
                                                ? colors.error
                                                    .withValues(alpha: 0.05)
                                                : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: hasAppointments && !isToday
                                        ? Border.all(
                                            color: colors.primary
                                                .withValues(alpha: 0.5),
                                            width: 2,
                                          )
                                        : isWeekend && !hasAppointments
                                            ? Border.all(
                                                color: colors.error
                                                    .withValues(alpha: 0.2),
                                                width: 1,
                                              )
                                            : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$dayNumber',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: isToday
                                            ? Colors.white
                                            : isWeekend
                                                ? colors.error
                                                : colors.textPrimary,
                                        fontWeight: isToday || hasAppointments
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                                // Randevu sayısı göstergesi
                                if (hasAppointments && appointmentCount > 0)
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: isToday
                                            ? Colors.white
                                            : colors.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.2),
                                            blurRadius: 2,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          '$appointmentCount',
                                          style: TextStyle(
                                            color: isToday
                                                ? colors.primary
                                                : Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : const SizedBox(),
                  );
                }),
              ),
            );
          }),

          const SizedBox(height: AppSpacing.md),

          // Quick Actions
          if (_isOwnProfile)
            _buildButton('Randevularım', colors, () {
              Navigator.pushNamed(context, '/appointments');
            }, isPrimary: true)
          else
            _buildButton('Randevu Oluştur', colors, () {
              Navigator.pushNamed(
                context,
                '/create-appointment',
                arguments: {'receiverId': _user?.id},
              );
            }, isPrimary: true),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık'
    ];
    return months[month - 1];
  }

  Widget _buildUpcomingAppointments(AppColors colors) {
    return FutureBuilder<List<AppointmentModel>>(
      future: _appointmentService.getAllAppointments(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(
              child: CircularProgressIndicator(color: colors.primary));
        }

        // Tüm randevuları al ve 24 saat içinde olanları filtrele
        final now = DateTime.now();
        final twentyFourHoursLater = now.add(Duration(hours: 24));
        final upcomingAppointments = snapshot.data!
            .where((appointment) =>
                appointment.dateTime.isAfter(now) &&
                appointment.dateTime.isBefore(twentyFourHoursLater) &&
                (appointment.status == AppointmentStatus.accepted ||
                    appointment.status == AppointmentStatus.pending))
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

        if (upcomingAppointments.isEmpty) {
          return Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 56, color: colors.textTertiary),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Yaklaşan randevu yok',
                    style: AppTypography.bodyLarge.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Takvim ekranından randevularınızı görüntüleyin',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: upcomingAppointments.take(3).map((appointment) {
            return Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 50,
                    decoration: BoxDecoration(
                      color: appointment.status == AppointmentStatus.accepted
                          ? colors.primary
                          : colors.secondary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.title,
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 14, color: colors.textSecondary),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '${appointment.dateTime.day}/${appointment.dateTime.month}/${appointment.dateTime.year}',
                              style: AppTypography.bodySmall
                                  .copyWith(color: colors.textSecondary),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Icon(Icons.access_time,
                                size: 14, color: colors.textSecondary),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '${appointment.dateTime.hour}:${appointment.dateTime.minute.toString().padLeft(2, '0')}',
                              style: AppTypography.bodySmall
                                  .copyWith(color: colors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: appointment.status == AppointmentStatus.accepted
                          ? colors.primary.withValues(alpha: 0.1)
                          : colors.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      appointment.status == AppointmentStatus.accepted
                          ? 'Kabul'
                          : 'Bekliyor',
                      style: AppTypography.labelSmall.copyWith(
                        color: appointment.status == AppointmentStatus.accepted
                            ? colors.primary
                            : colors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  IconData _getSocialMediaIcon(String url) {
    final lowerUrl = url.toLowerCase();
    if (lowerUrl.contains('twitter.com') || lowerUrl.contains('x.com')) {
      return Icons.close; // X (Twitter) icon
    } else if (lowerUrl.contains('instagram.com')) {
      return Icons.camera_alt;
    } else if (lowerUrl.contains('linkedin.com')) {
      return Icons.work;
    } else if (lowerUrl.contains('facebook.com')) {
      return Icons.facebook;
    } else if (lowerUrl.contains('github.com')) {
      return Icons.code;
    } else if (lowerUrl.contains('youtube.com')) {
      return Icons.play_circle;
    } else if (lowerUrl.contains('tiktok.com')) {
      return Icons.music_note;
    } else {
      return Icons.link;
    }
  }
}
