import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/components/buttons/secondary_button.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_animations.dart';
import '../design_system/tokens/app_shadows.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: AppAnimations.fadeIn,
      vsync: this,
    );
    _slideController = AnimationController(
      duration: AppAnimations.slideIn,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: AppAnimations.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: AppAnimations.easeOut,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, ThemeProvider>(
      builder: (context, languageProvider, themeProvider, child) {
        final isTurkish = languageProvider.currentLanguage == 'tr';
        final isDark = themeProvider.isDarkMode;
        final colors = AppColors(isDark: isDark);

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        colors.background,
                        colors.surface,
                        colors.primaryDark.withValues(alpha: 0.3),
                        colors.secondaryDark.withValues(alpha: 0.3),
                      ]
                    : [
                        colors.primary,
                        colors.secondary,
                        colors.accent.withValues(alpha: 0.8),
                        colors.primaryLight,
                      ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: AppSpacing.screenPadding,
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xl),

                    // App Logo and Title
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.2),
                                  Colors.white.withValues(alpha: 0.1),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(60),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 2,
                              ),
                              boxShadow: AppShadows.getShadowLG(isDark),
                            ),
                            child: const Icon(
                              Icons.calendar_today_rounded,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          Text(
                            'Randeups',
                            style: AppTypography.displayLarge.copyWith(
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -1,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  offset: const Offset(0, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            isTurkish
                                ? 'Modern Randevu ve Sosyal Ağ Platformu'
                                : 'Modern Appointment and Social Network Platform',
                            style: AppTypography.bodyLarge.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.huge),

                    // Statistics Section
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: BaseCard(
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          borderColor: Colors.white.withValues(alpha: 0.2),
                          padding: AppSpacing.paddingXL,
                          enableHoverEffect: false,
                          child: Column(
                            children: [
                              Text(
                                isTurkish
                                    ? 'Platform İstatistikleri'
                                    : 'Platform Statistics',
                                style: AppTypography.headingMedium.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatItem(
                                      '10K+',
                                      isTurkish
                                          ? 'Aktif Kullanıcı'
                                          : 'Active Users',
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildStatItem(
                                      '50K+',
                                      isTurkish ? 'Randevu' : 'Appointments',
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildStatItem(
                                      '99%',
                                      isTurkish ? 'Memnuniyet' : 'Satisfaction',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),

                    // App Description
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: BaseCard(
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          borderColor: Colors.white.withValues(alpha: 0.2),
                          padding: AppSpacing.paddingXXL,
                          borderRadius: 24,
                          enableHoverEffect: false,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: AppSpacing.paddingMD,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0.2),
                                          Colors.white.withValues(alpha: 0.1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.star_rounded,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.lg),
                                  Expanded(
                                    child: Text(
                                      isTurkish
                                          ? 'Neden Randeups?'
                                          : 'Why Randeups?',
                                      style: AppTypography.headingLarge.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                isTurkish
                                    ? 'Güvenli sosyal bağlantılar kurun, akıllı randevu sistemi ile zamanınızı optimize edin ve gerçek zamanlı mesajlaşma ile iletişiminizi güçlendirin.'
                                    : 'Establish secure social connections, optimize your time with a smart appointment system, and strengthen your communication with real-time messaging.',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),

                    // Key Features
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            Text(
                              isTurkish ? 'Ana Özellikler' : 'Main Features',
                              style: AppTypography.headingLarge.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildFeatureItem(
                                    icon: Icons.people_alt_rounded,
                                    title: isTurkish ? 'Sosyal' : 'Social',
                                    subtitle: isTurkish
                                        ? 'Takip Sistemi'
                                        : 'Follow System',
                                    isDark: isDark,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: _buildFeatureItem(
                                    icon: Icons.calendar_today_rounded,
                                    title: isTurkish ? 'Randevu' : 'Appointment',
                                    subtitle:
                                        isTurkish ? 'Yönetimi' : 'Management',
                                    isDark: isDark,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: _buildFeatureItem(
                                    icon: Icons.chat_bubble_rounded,
                                    title: isTurkish ? 'Mesajlaşma' : 'Messaging',
                                    subtitle:
                                        isTurkish ? 'Platformu' : 'Platform',
                                    isDark: isDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),

                    // Feature Details
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            _buildFeatureDetail(
                              icon: Icons.security_rounded,
                              title: isTurkish
                                  ? 'Güvenli Kimlik Doğrulama'
                                  : 'Secure Authentication',
                              description: isTurkish
                                  ? 'Google ile giriş, e-posta doğrulama ve 5 günlük doğrulama süresi ile güvenli hesap yönetimi.'
                                  : 'Secure account management with Google login, email verification and 5-day verification period.',
                              isDark: isDark,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildFeatureDetail(
                              icon: Icons.notifications_active_rounded,
                              title: isTurkish
                                  ? 'Akıllı Bildirimler'
                                  : 'Smart Notifications',
                              description: isTurkish
                                  ? 'Takip istekleri, randevu talepleri, mesajlar ve önemli güncellemeler için kapsamlı bildirim sistemi.'
                                  : 'Comprehensive notification system for follow requests, appointment requests, messages and important updates.',
                              isDark: isDark,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildFeatureDetail(
                              icon: Icons.schedule_rounded,
                              title: isTurkish
                                  ? 'Akıllı Randevu Sistemi'
                                  : 'Smart Appointment System',
                              description: isTurkish
                                  ? 'Müsaitlik durumunuzu ayarlayın, otomatik kabul sistemi kullanın ve takvim entegrasyonu ile randevularınızı organize edin.'
                                  : 'Set your availability, use automatic acceptance system and organize your appointments with calendar integration.',
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),

                    // Testimonial
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: BaseCard(
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          borderColor: Colors.white.withValues(alpha: 0.2),
                          padding: AppSpacing.paddingXL,
                          enableHoverEffect: false,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isTurkish
                                              ? 'Ahmet Yılmaz'
                                              : 'Ahmet Yilmaz',
                                          style: AppTypography.headingSmall
                                              .copyWith(
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          isTurkish
                                              ? 'Freelance Tasarımcı'
                                              : 'Freelance Designer',
                                          style: AppTypography.bodySmall
                                              .copyWith(
                                            color: Colors.white
                                                .withValues(alpha: 0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: List.generate(
                                      5,
                                      (index) => const Icon(
                                        Icons.star_rounded,
                                        color: Colors.amber,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                isTurkish
                                    ? '"Randeups sayesinde müşterilerimle randevularımı çok daha kolay yönetebiliyorum. Sosyal özellikleri de harika!"'
                                    : '"Thanks to Randeups, I can manage my appointments with my clients much more easily. The social features are also great!"',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontStyle: FontStyle.italic,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.huge),

                    // Action Buttons
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            PrimaryButton(
                              text: isTurkish ? 'Giriş Yap' : 'Sign In',
                              onPressed: () {
                                Navigator.pushNamed(context, '/login');
                              },
                              icon: Icons.login_rounded,
                              width: double.infinity,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            SecondaryButton(
                              text: isTurkish ? 'Kayıt Ol' : 'Sign Up',
                              onPressed: () {
                                Navigator.pushNamed(context, '/register');
                              },
                              icon: Icons.person_add_rounded,
                              width: double.infinity,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return BaseCard(
      backgroundColor: Colors.white.withValues(alpha: 0.1),
      borderColor: Colors.white.withValues(alpha: 0.2),
      padding: AppSpacing.paddingLG,
      borderRadius: 16,
      enableHoverEffect: false,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.2),
                  Colors.white.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            style: AppTypography.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.1,
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTypography.labelSmall.copyWith(
              fontSize: 8.5,
              color: Colors.white.withValues(alpha: 0.8),
              height: 1.1,
              letterSpacing: -0.2,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.displaySmall.copyWith(
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFeatureDetail({
    required IconData icon,
    required String title,
    required String description,
    required bool isDark,
  }) {
    return BaseCard(
      backgroundColor: Colors.white.withValues(alpha: 0.1),
      borderColor: Colors.white.withValues(alpha: 0.2),
      padding: AppSpacing.paddingLG,
      borderRadius: 16,
      enableHoverEffect: false,
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.2),
                  Colors.white.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.headingSmall.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
