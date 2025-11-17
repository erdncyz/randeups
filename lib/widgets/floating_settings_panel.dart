import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_animations.dart';
import '../design_system/tokens/app_shadows.dart';
import '../design_system/tokens/app_spacing.dart';

/// Floating settings panel with theme and language controls
/// Migrated to use design system tokens for consistency
class FloatingSettingsPanel extends StatefulWidget {
  const FloatingSettingsPanel({super.key});

  @override
  State<FloatingSettingsPanel> createState() => _FloatingSettingsPanelState();
}

class _FloatingSettingsPanelState extends State<FloatingSettingsPanel>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _buttonController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _buttonRotation;
  late Animation<Offset> _slideAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.fadeIn,
      vsync: this,
    );
    _buttonController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.spring,
    ));
    
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.easeInOut,
    ));
    
    _buttonRotation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _buttonController,
      curve: AppAnimations.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.easeOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  void _togglePanel() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
        _buttonController.forward();
      } else {
        _animationController.reverse();
        _buttonController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final colors = AppColors(isDark: isDark);
        final currentLanguage = languageProvider.currentLanguage;

        return Positioned(
          top: MediaQuery.of(context).padding.top + AppSpacing.xl,
          right: AppSpacing.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Main Settings Button
              GestureDetector(
                onTap: _togglePanel,
                child: AnimatedBuilder(
                  animation: _buttonRotation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _buttonRotation.value * 3.14159,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.primary,
                              colors.secondary,
                              colors.accent,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: colors.border.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: AppShadows.getShadowLG(isDark),
                        ),
                        child: Icon(
                          _isExpanded ? Icons.close : Icons.settings,
                          color: isDark ? colors.textPrimary : Colors.white,
                          size: 26,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Settings Panel
              if (_isExpanded)
                SlideTransition(
                  position: _slideAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: FadeTransition(
                      opacity: _opacityAnimation,
                      child: Container(
                        width: 280,
                        padding: AppSpacing.paddingXL,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: colors.border,
                            width: 1.5,
                          ),
                          boxShadow: AppShadows.getShadowLG(isDark),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Header
                            Row(
                              children: [
                                Container(
                                  padding: AppSpacing.paddingSM,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        colors.primary.withOpacity(0.2),
                                        colors.secondary.withOpacity(0.2),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: colors.primary.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.settings,
                                    color: colors.primary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Text(
                                  currentLanguage == 'tr' ? 'Ayarlar' : 'Settings',
                                  style: AppTypography.headingMedium.copyWith(
                                    color: colors.textPrimary,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppSpacing.xl),

                            // Theme Toggle
                            _buildLuxurySettingItem(
                              icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                              title: isDark ? 'Açık Tema' : 'Koyu Tema',
                              subtitle: isDark ? 'Açık temaya geç' : 'Koyu temaya geç',
                              onTap: () {
                                themeProvider.toggleTheme();
                                _togglePanel(); // Close panel after theme change
                              },
                              colors: colors,
                              isDark: isDark,
                              isActive: true,
                            ),

                            const SizedBox(height: AppSpacing.lg),

                            // Language Toggle
                            _buildLuxurySettingItem(
                              icon: Icons.language_rounded,
                              title: currentLanguage == 'tr' ? 'English' : 'Türkçe',
                              subtitle: currentLanguage == 'tr' ? 'Switch to English' : 'Türkçeye geç',
                              onTap: () async {
                                await languageProvider.toggleLanguage();
                                _togglePanel(); // Close panel after language change
                              },
                              colors: colors,
                              isDark: isDark,
                              isActive: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLuxurySettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required AppColors colors,
    required bool isDark,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.paddingLG,
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colors.border,
            width: 1.5,
          ),
          boxShadow: AppShadows.getShadowSM(isDark),
        ),
        child: Row(
          children: [
            Container(
              padding: AppSpacing.paddingMD,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.primary.withOpacity(0.25),
                    colors.secondary.withOpacity(0.25),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.primary.withOpacity(0.4),
                  width: 1.5,
                ),
              ),
              child: Icon(
                icon,
                color: colors.primary,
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
                      color: colors.textPrimary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: AppSpacing.paddingSM,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.primary.withOpacity(0.2),
                    colors.primary.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: colors.primary,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
