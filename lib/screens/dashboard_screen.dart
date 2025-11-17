import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import '../models/user_model.dart';
import '../services/auth_service.dart';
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
  UserModel? _user;
  bool _isLoading = true;
  Stream<UserModel?>? _userStream;
  StreamSubscription<UserModel?>? _userSubscription;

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
                color: isDark ? DarkColors.textPrimary : LightColors.textPrimary,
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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final appColors = AppColors(isDark: isDark);

    return Scaffold(
      body: ScreenWrapper(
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
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Row(
                    children: [
                      // Profile Photo
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/profile');
                        },
                        child: Container(
                          width: 80,
                          height: 80,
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
                                  ? CachedNetworkImage(
                                      imageUrl: _user!.photoURL!,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          Container(
                                        color: appColors.surfaceVariant,
                                        child: Icon(
                                          Icons.person,
                                          size: 40,
                                          color: appColors.textSecondary,
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Icon(
                                        Icons.person,
                                        size: 40,
                                        color: appColors.textSecondary,
                                      ),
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

                      const SizedBox(width: AppSpacing.xl),

                      // Welcome Text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hoş Geldiniz! 👋',
                              style: AppTypography.labelMedium.copyWith(
                                color: appColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _user?.displayName ?? 'Kullanıcı',
                              style: AppTypography.displaySmall.copyWith(
                                color: appColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Bugün harika bir gün!',
                              style: AppTypography.bodyMedium.copyWith(
                                color: appColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Settings Button
                      IconButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/settings'),
                        icon: Icon(
                          Icons.settings_rounded,
                          color: appColors.textPrimary,
                          size: 24,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: appColors.surfaceVariant,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),

            // Stats Section
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'İstatistikler',
                      style: AppTypography.headingLarge.copyWith(
                        color: appColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatsCard(
                            'Takipçi',
                            '${_user?.followers.length ?? 0}',
                            Icons.people,
                            appColors.primary,
                            isDark,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/followers-following',
                                arguments: {
                                  'userId': _user!.id,
                                  'initialTab': 0,
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: _buildStatsCard(
                            'Takip',
                            '${_user?.following.length ?? 0}',
                            Icons.person_add,
                            appColors.secondary,
                            isDark,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/followers-following',
                                arguments: {
                                  'userId': _user!.id,
                                  'initialTab': 1,
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),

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

                    // Second Row - Discovery & Communication
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickAction(
                            'Kullanıcıları Keşfet',
                            Icons.explore_rounded,
                            appColors.primary,
                            () => Navigator.pushNamed(context, '/discover'),
                            isDark,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: _buildQuickAction(
                            'Mesajlar',
                            Icons.message_rounded,
                            appColors.error,
                            () => Navigator.pushNamed(context, '/messages'),
                            isDark,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Third Row - Calendar & Settings
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickAction(
                            'Takvim',
                            Icons.calendar_month_rounded,
                            appColors.info,
                            () => Navigator.pushNamed(context, '/calendar'),
                            isDark,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: _buildQuickAction(
                            'Randevu Ayarları',
                            Icons.settings_rounded,
                            appColors.success,
                            () => Navigator.pushNamed(
                                context, '/appointment-settings'),
                            isDark,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Fourth Row - Notifications
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickAction(
                            'Bildirimler',
                            Icons.notifications_rounded,
                            appColors.accent,
                            () => Navigator.pushNamed(
                                context, '/notifications'),
                            isDark,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: _buildQuickAction(
                            'Ayarlar',
                            Icons.settings_applications_rounded,
                            appColors.secondary,
                            () => Navigator.pushNamed(context, '/settings'),
                            isDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}
