import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_animations.dart';
import '../providers/language_provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  int _currentPage = 0;

  List<OnboardingItem> _getOnboardingItems(LanguageProvider languageProvider) {
    return [
      OnboardingItem(
        icon: Icons.people_alt_rounded,
        title: languageProvider.getText('onboarding_social_connections'),
        description: languageProvider.getText('onboarding_social_connections_desc'),
        gradient: [Color(0xFF667eea), Color(0xFF764ba2)],
      ),
      OnboardingItem(
        icon: Icons.calendar_today_rounded,
        title: languageProvider.getText('onboarding_smart_appointment'),
        description: languageProvider.getText('onboarding_smart_appointment_desc'),
        gradient: [Color(0xFFf093fb), Color(0xFFf5576c)],
      ),
      OnboardingItem(
        icon: Icons.chat_bubble_rounded,
        title: languageProvider.getText('onboarding_messaging'),
        description: languageProvider.getText('onboarding_messaging_desc'),
        gradient: [Color(0xFF4facfe), Color(0xFF00f2fe)],
      ),
      OnboardingItem(
        icon: Icons.notifications_active_rounded,
        title: languageProvider.getText('onboarding_notifications'),
        description: languageProvider.getText('onboarding_notifications_desc'),
        gradient: [Color(0xFF43e97b), Color(0xFF38f9d7)],
      ),
      OnboardingItem(
        icon: Icons.security_rounded,
        title: languageProvider.getText('onboarding_security'),
        description: languageProvider.getText('onboarding_security_desc'),
        gradient: [Color(0xFFfa709a), Color(0xFFfee140)],
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      duration: AppAnimations.screenFade,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
    // Do not reset animations on swipe to keep transitions smooth
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final onboardingItems = _getOnboardingItems(languageProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.primary,
              colors.secondary,
              colors.accent,
              colors.primaryDark,
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: AppSpacing.paddingXXL,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Randeups',
                      style: AppTypography.displayMedium.copyWith(
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.3),
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${_currentPage + 1}/${onboardingItems.length}',
                        style: AppTypography.labelLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Page Content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: onboardingItems.length,
                  itemBuilder: (context, index) {
                    final item = onboardingItems[index];
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Icon Container
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: item.gradient,
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(60),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: item.gradient[0].withOpacity(0.4),
                                      blurRadius: 30,
                                      offset: const Offset(0, 15),
                                      spreadRadius: 5,
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: index == 0
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(60),
                                        child: Container(
                                          padding: const EdgeInsets.all(15),
                                          color: Colors.white,
                                          child: Image.asset(
                                            'logo/randeups_logo.png',
                                            width: 90,
                                            height: 90,
                                          ),
                                        ),
                                      )
                                    : Icon(
                                        item.icon,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                              ),

                              const SizedBox(height: AppSpacing.huge),

                              // Title
                              Text(
                                item.title,
                                style: AppTypography.displayLarge.copyWith(
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      offset: const Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: AppSpacing.xxl),

                              // Description
                              Container(
                                padding: AppSpacing.paddingXXL,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  item.description,
                                  style: AppTypography.bodyLarge.copyWith(
                                    color: Colors.white,
                                    height: 1.6,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Navigation
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xxxl),
                child: Column(
                  children: [
                    // Page Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        onboardingItems.length,
                        (index) => AnimatedContainer(
                          duration: AppAnimations.normal,
                          curve: AppAnimations.easeInOut,
                          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                          width: _currentPage == index ? 32 : 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? Colors.white
                                : Colors.white.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: _currentPage == index
                                ? [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.5),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),

                    // Get Started Button
                    PrimaryButton(
                      text: _currentPage == onboardingItems.length - 1
                          ? languageProvider.getText('get_started')
                          : languageProvider.getText('continue_button'),
                      onPressed: () {
                        if (_currentPage == onboardingItems.length - 1) {
                          _completeOnboarding();
                        } else {
                          _pageController.nextPage(
                            duration: AppAnimations.slow,
                            curve: AppAnimations.easeInOut,
                          );
                        }
                      },
                      icon: _currentPage == onboardingItems.length - 1
                          ? Icons.rocket_launch_rounded
                          : Icons.arrow_forward_rounded,
                      width: double.infinity,
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Skip Button
                    if (_currentPage < onboardingItems.length - 1)
                      TextButton(
                        onPressed: _completeOnboarding,
                        child: Text(
                          languageProvider.getText('skip'),
                          style: AppTypography.bodyLarge.copyWith(
                            color: Colors.white.withOpacity(0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingItem {
  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradient;

  OnboardingItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
  });
}
