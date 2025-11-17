import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_animations.dart';
import '../design_system/tokens/app_shadows.dart';
import '../design_system/tokens/app_spacing.dart';

/// Floating settings button with expandable menu
/// Migrated to use design system tokens for consistency
class FloatingSettingsButton extends StatefulWidget {
  const FloatingSettingsButton({super.key});

  @override
  State<FloatingSettingsButton> createState() => _FloatingSettingsButtonState();
}

class _FloatingSettingsButtonState extends State<FloatingSettingsButton>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.fast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: AppAnimations.scaleNormal,
      end: AppAnimations.scalePressed,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
    
    if (_isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isExpanded) ...[
          // Language Toggle
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.lg),
            decoration: BoxDecoration(
              boxShadow: AppShadows.getShadowMD(isDark),
              shape: BoxShape.circle,
            ),
            child: FloatingActionButton(
              heroTag: 'language',
              onPressed: () {
                languageProvider.setLanguage(
                  languageProvider.currentLanguage == 'tr' ? 'en' : 'tr',
                );
              },
              backgroundColor: colors.secondary,
              child: Text(
                languageProvider.currentLanguage == 'tr' ? '🇹🇷' : '🇺🇸',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          
          // Theme Toggle
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.lg),
            decoration: BoxDecoration(
              boxShadow: AppShadows.getShadowMD(isDark),
              shape: BoxShape.circle,
            ),
            child: FloatingActionButton(
              heroTag: 'theme',
              onPressed: () {
                themeProvider.toggleTheme();
              },
              backgroundColor: isDark ? colors.surface : colors.surfaceVariant,
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: isDark ? colors.textPrimary : colors.textPrimary,
              ),
            ),
          ),
          
          // Settings Button
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.lg),
            decoration: BoxDecoration(
              boxShadow: AppShadows.getShadowMD(isDark),
              shape: BoxShape.circle,
            ),
            child: FloatingActionButton(
              heroTag: 'settings_page',
              onPressed: () {
                Navigator.pushNamed(context, '/settings');
              },
              backgroundColor: colors.warning,
              child: Icon(
                Icons.settings_rounded,
                color: isDark ? colors.textPrimary : Colors.white,
              ),
            ),
          ),
        ],
        
        // Main Settings Button
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: AppShadows.getShadowLG(isDark),
                  shape: BoxShape.circle,
                ),
                child: FloatingActionButton(
                  heroTag: 'settings',
                  onPressed: _toggleExpanded,
                  backgroundColor: colors.primary,
                  child: Icon(
                    _isExpanded ? Icons.close_rounded : Icons.settings_rounded,
                    color: isDark ? colors.textPrimary : Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
