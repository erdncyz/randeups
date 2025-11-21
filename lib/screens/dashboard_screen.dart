import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/message_service.dart';
import '../providers/theme_provider.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/components/cards/stats_card.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_shadows.dart';
import '../design_system/tokens/app_animations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();
  final MessageService _messageService = MessageService();
  UserModel? _user;
  bool _isLoading = true;
  Stream<UserModel?>? _userStream;
  StreamSubscription<UserModel?>? _userSubscription;
  StreamSubscription<int>? _notificationCountSubscription;
  int _unreadNotificationsCount = 0;
  int _unreadMessagesCount = 0;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: AppAnimations.slowest,
      vsync: this,
    );

    _slideController = AnimationController(
      duration: AppAnimations.screenScale,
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

    _loadUserProfile();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    _notificationCountSubscription?.cancel();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      final current = _authService.currentUser;
      if (current == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }
      _userStream = _authService.streamUser(current.uid);
      _userSubscription = _userStream!.listen((user) {
        if (!mounted) return;
        setState(() {
          _user = user;
          _isLoading = false;
        });
      });

      // Load notification and message counts
      _loadNotificationCount();
      _loadMessageCount();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }

    _fadeController.forward();
    Future.delayed(AppAnimations.staggerDelay, () {
      _slideController.forward();
    });
  }

  Future<void> _loadNotificationCount() async {
    try {
      // Stream ile gerçek zamanlı bildirim sayısını dinle
      _notificationCountSubscription =
          _notificationService.getUnreadCount().listen((count) {
        if (mounted) {
          setState(() {
            _unreadNotificationsCount = count;
          });
        }
      });
    } catch (e) {
      print('Error loading notification count: $e');
    }
  }

  Future<void> _loadMessageCount() async {
    try {
      final count = await _messageService.getUnreadMessageCount();
      if (mounted) {
        setState(() {
          _unreadMessagesCount = count;
        });
      }
    } catch (e) {
      print('Error loading message count: $e');
    }
  }

  String _cleanPhotoUrl(String photoUrl) {
    try {
      final uri = Uri.parse(photoUrl);
      if (uri.host.contains('googleusercontent.com')) {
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

  Widget _buildQuickAction(String title, IconData icon, Color color,
      VoidCallback onTap, bool isDark) {
    return BaseCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: SizedBox(
        height: 100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Container
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color,
                    color.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
            const Spacer(),
            // Title
            Text(
              title,
              style: AppTypography.labelLarge.copyWith(
                color:
                    isDark ? DarkColors.textPrimary : LightColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(
      String title, String value, IconData icon, Color color, bool isDark,
      {VoidCallback? onTap}) {
    return StatsCard(
      title: title,
      value: value,
      icon: icon,
      iconColor: color,
      onTap: onTap,
      compact: true,
    );
  }

  Widget _buildStatColumn(String value, String label, AppColors colors,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStat(String value, String label, AppColors colors,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineStatItem(String value, String label, AppColors colors,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.headingMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: colors.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final appColors = AppColors(isDark: isDark);

    return Scaffold(
      body: ScreenWrapper(
        scrollable: true,
        isLoading: _isLoading,
        loadingMessage: 'Profil yükleniyor...',
        hasError: _user == null && !_isLoading,
        errorMessage: 'Profil yüklenemedi',
        onRetry: _loadUserProfile,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: BaseCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      // Profile Photo and Name
                      Row(
                        children: [
                          // Profile Photo
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/profile');
                            },
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    appColors.primary,
                                    appColors.secondary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: AppShadows.getShadowMD(isDark),
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: appColors.surface,
                                ),
                                child: ClipOval(
                                  child: _user?.photoURL != null &&
                                          _user!.photoURL!.isNotEmpty
                                      ? Image.network(
                                          _cleanPhotoUrl(_user!.photoURL!),
                                          fit: BoxFit.cover,
                                          width: 60,
                                          height: 60,
                                          loadingBuilder: (context, child,
                                              loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return Container(
                                              color: appColors.surfaceVariant,
                                              child: Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  color: appColors.primary,
                                                  strokeWidth: 2,
                                                  value: loadingProgress
                                                              .expectedTotalBytes !=
                                                          null
                                                      ? loadingProgress
                                                              .cumulativeBytesLoaded /
                                                          loadingProgress
                                                              .expectedTotalBytes!
                                                      : null,
                                                ),
                                              ),
                                            );
                                          },
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            print(
                                                'Dashboard photo error: $error');
                                            print(
                                                'Photo URL: ${_user!.photoURL}');
                                            return Container(
                                              color: appColors.surfaceVariant,
                                              child: Icon(
                                                Icons.person,
                                                size: 40,
                                                color: appColors.textSecondary,
                                              ),
                                            );
                                          },
                                        )
                                      : Icon(
                                          Icons.person,
                                          size: 40,
                                          color: appColors.textSecondary,
                                        ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Welcome Text
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(context, '/profile');
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Merhaba 👋',
                                    style: TextStyle(
                                      color: appColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _user?.displayName ?? 'Kullanıcı',
                                    style: TextStyle(
                                      color: appColors.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -0.3,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Action Icons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    Navigator.pushNamed(context, '/discover'),
                                icon: Icon(
                                  Icons.explore_rounded,
                                  color: appColors.textPrimary,
                                  size: 22,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: appColors.surfaceVariant,
                                  padding: const EdgeInsets.all(8),
                                  minimumSize: const Size(36, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildIconButtonWithBadge(
                                icon: Icons.message_rounded,
                                count: _unreadMessagesCount,
                                onPressed: () async {
                                  await Navigator.pushNamed(
                                      context, '/messages');
                                  _loadMessageCount();
                                },
                                colors: appColors,
                              ),
                              const SizedBox(width: 8),
                              _buildIconButtonWithBadge(
                                icon: Icons.notifications_rounded,
                                count: _unreadNotificationsCount,
                                onPressed: () async {
                                  await Navigator.pushNamed(
                                      context, '/notifications');
                                  _loadNotificationCount();
                                },
                                colors: appColors,
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Stats Row at Bottom
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: _buildStatColumn(
                              '${_user?.followers.length ?? 0}',
                              'Takipçi',
                              appColors,
                              onTap: () {
                                if (_user != null) {
                                  Navigator.pushNamed(
                                    context,
                                    '/followers-following',
                                    arguments: {
                                      'userId': _user!.id,
                                      'initialTab': 0,
                                    },
                                  );
                                }
                              },
                            ),
                          ),
                          Container(
                            width: 1.5,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  appColors.border.withValues(alpha: 0.1),
                                  appColors.border.withValues(alpha: 0.6),
                                  appColors.border.withValues(alpha: 0.1),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _buildStatColumn(
                              '${_user?.following.length ?? 0}',
                              'Takip',
                              appColors,
                              onTap: () {
                                if (_user != null) {
                                  Navigator.pushNamed(
                                    context,
                                    '/followers-following',
                                    arguments: {
                                      'userId': _user!.id,
                                      'initialTab': 1,
                                    },
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),

                      // Action Buttons (Web only)
                      if (kIsWeb) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/discover'),
                              icon: Icon(
                                Icons.explore_rounded,
                                color: appColors.textPrimary,
                                size: 22,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: appColors.surfaceVariant,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _buildIconButtonWithBadge(
                              icon: Icons.notifications_rounded,
                              count: _unreadNotificationsCount,
                              onPressed: () async {
                                await Navigator.pushNamed(
                                    context, '/notifications');
                                _loadNotificationCount();
                              },
                              colors: appColors,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _buildIconButtonWithBadge(
                              icon: Icons.message_rounded,
                              count: _unreadMessagesCount,
                              onPressed: () async {
                                await Navigator.pushNamed(context, '/messages');
                                _loadMessageCount();
                              },
                              colors: appColors,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Quick Actions
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hızlı Erişim',
                      style: AppTypography.headingLarge.copyWith(
                        color: appColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // First Row - Main Actions
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickAction(
                            'Yeni Randevu',
                            Icons.add_circle_rounded,
                            appColors.warning,
                            () => Navigator.pushNamed(
                                context, '/create-appointment'),
                            isDark,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: _buildQuickAction(
                            'Randevularım',
                            Icons.calendar_today_rounded,
                            appColors.info,
                            () async {
                              await Navigator.pushNamed(
                                  context, '/appointments');
                            },
                            isDark,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Second Row - Calendar (centered)
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickAction(
                            'Takvim',
                            Icons.calendar_month_rounded,
                            appColors.accent,
                            () => Navigator.pushNamed(context, '/calendar'),
                            isDark,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: SizedBox()), // Empty space for symmetry
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),

            // Extra bottom padding for safe area
            SizedBox(
                height: MediaQuery.of(context).padding.bottom + AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

Widget _buildIconButtonWithBadge({
  required IconData icon,
  required int count,
  required VoidCallback onPressed,
  required AppColors colors,
}) {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: colors.textPrimary,
          size: 22,
        ),
        style: IconButton.styleFrom(
          backgroundColor: colors.surfaceVariant,
          padding: const EdgeInsets.all(8),
          minimumSize: const Size(36, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      if (count > 0)
        Positioned(
          right: 2,
          top: 2,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colors.error,
              shape: BoxShape.circle,
              border: Border.all(color: colors.surface, width: 1.5),
            ),
            constraints: const BoxConstraints(
              minWidth: 16,
              minHeight: 16,
            ),
            child: Center(
              child: Text(
                count > 99 ? '99+' : count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
