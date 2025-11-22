import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/cards/notification_card.dart';
import '../design_system/components/feedback/empty_state.dart';
import '../design_system/components/feedback/loading_indicator.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_animations.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();

  List<UserModel> _users = [];
  NotificationType? _selectedType;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: AppAnimations.screenFade,
      vsync: this,
    );

    _slideController = AnimationController(
      duration: AppAnimations.screenSlide,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _loadUsers();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _authService.getAllUsers();
      setState(() {
        _users = users;
      });
    } catch (e) {
      // Handle error silently
    }

    _fadeController.forward();
    Future.delayed(AppAnimations.staggerDelay, () {
      _slideController.forward();
    });
  }

  UserModel? _getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  void _handleNotificationTap(NotificationModel notification) async {
    // Mark as read
    await _notificationService.markAsRead(notification.id);

    // Navigate based on notification type
    switch (notification.type) {
      case NotificationType.appointmentRequest:
      case NotificationType.appointmentAccepted:
      case NotificationType.appointmentRejected:
      case NotificationType.appointmentCancelled:
        if (notification.appointmentId != null) {
          Navigator.pushNamed(context, '/appointments');
        }
        break;
      case NotificationType.newFollower:
        if (notification.senderId != null) {
          Navigator.pushNamed(
            context,
            '/profile',
            arguments: notification.senderId,
          );
        }
        break;
      case NotificationType.newMessage:
        if (notification.senderId != null) {
          final sender = _getUserById(notification.senderId!);
          Navigator.pushNamed(
            context,
            '/chat',
            arguments: {
              'userId': notification.senderId!,
              'userName': sender?.displayName ?? 'Bilinmeyen Kullanıcı',
            },
          );
        }
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Bildirimler',
        showBackButton: true,
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: colors.textPrimary,
            ),
            onSelected: (value) async {
              switch (value) {
                case 'mark_all_read':
                  await _notificationService.markAllAsRead();
                  break;
                case 'delete_all':
                  await _showDeleteAllDialog();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mark_all_read',
                child: Row(
                  children: [
                    Icon(Icons.mark_email_read, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Text('Tümünü Okundu İşaretle'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete_all',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, size: 20, color: colors.error),
                    const SizedBox(width: AppSpacing.sm),
                    Text('Tümünü Sil', style: TextStyle(color: colors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListScreenWrapper(
        child: Column(
          children: [
            // Filter Buttons
            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  height: 50,
                  margin: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                    vertical: AppSpacing.md,
                  ),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildFilterButton('Tümü', null, colors),
                      const SizedBox(width: AppSpacing.sm),
                      _buildFilterButton('Randevular',
                          NotificationType.appointmentRequest, colors),
                      const SizedBox(width: AppSpacing.sm),
                      _buildFilterButton(
                          'Takipçiler', NotificationType.newFollower, colors),
                    ],
                  ),
                ),
              ),
            ),

            // Notifications List
            Expanded(
              child: StreamBuilder<List<NotificationModel>>(
                stream: _notificationService.getUserNotifications(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return EmptyState(
                      icon: Icons.error_outline,
                      title: 'Hata Oluştu',
                      message: 'Bildirimler yüklenemedi',
                    );
                  }

                  if (!snapshot.hasData) {
                    return LoadingIndicator.spinner(
                      message: 'Bildirimler yükleniyor...',
                    );
                  }

                  final notifications = snapshot.data!;
                  final filteredNotifications = _selectedType != null
                      ? notifications.where((n) {
                          // Randevular filtresi için tüm randevu tiplerini göster
                          if (_selectedType ==
                              NotificationType.appointmentRequest) {
                            return n.type ==
                                    NotificationType.appointmentRequest ||
                                n.type ==
                                    NotificationType.appointmentAccepted ||
                                n.type ==
                                    NotificationType.appointmentRejected ||
                                n.type ==
                                    NotificationType.appointmentCancelled ||
                                n.type == NotificationType.appointmentReminder;
                          }
                          // Takipçiler filtresi için tüm takip tiplerini göster
                          if (_selectedType == NotificationType.newFollower) {
                            return n.type == NotificationType.newFollower ||
                                n.type == NotificationType.followRequest ||
                                n.type == NotificationType.followAccepted;
                          }
                          return n.type == _selectedType;
                        }).toList()
                      : notifications;

                  if (filteredNotifications.isEmpty) {
                    return EmptyState(
                      icon: Icons.notifications_none,
                      title: 'Henüz bildiriminiz yok',
                      message: 'Yeni aktiviteler burada görünecek',
                    );
                  }

                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl),
                      itemCount: filteredNotifications.length,
                      // Add cache extent for better scrolling performance
                      cacheExtent: 100,
                      itemBuilder: (context, index) {
                        final notification = filteredNotifications[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: NotificationCard(
                            notification: notification,
                            onTap: () => _handleNotificationTap(notification),
                            onDismiss: () async {
                              await _notificationService
                                  .deleteNotification(notification.id);
                            },
                            onAccept: notification.type ==
                                    NotificationType.followRequest
                                ? () async {
                                    if (notification.senderId != null) {
                                      await _authService.acceptFollowRequest(
                                          notification.senderId!);
                                      await _notificationService
                                          .deleteNotification(notification.id);
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Takip isteği kabul edildi')),
                                        );
                                      }
                                    }
                                  }
                                : null,
                            onReject: notification.type ==
                                    NotificationType.followRequest
                                ? () async {
                                    if (notification.senderId != null) {
                                      await _authService.rejectFollowRequest(
                                          notification.senderId!);
                                      await _notificationService
                                          .deleteNotification(notification.id);
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Takip isteği reddedildi')),
                                        );
                                      }
                                    }
                                  }
                                : null,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(
      String text, NotificationType? type, AppColors colors) {
    final isSelected = _selectedType == type;
    return AnimatedContainer(
      duration: AppAnimations.fast,
      height: 48,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [colors.primary, colors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSelected ? null : colors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? colors.primary : colors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedType = type;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              text,
              style: AppTypography.labelLarge.copyWith(
                color: isSelected ? Colors.white : colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDeleteAllDialog() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Tüm Bildirimleri Sil'),
        content:
            Text('Tüm bildirimlerinizi silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              await _notificationService.deleteAllNotifications();
              Navigator.pop(context);
            },
            child: Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
