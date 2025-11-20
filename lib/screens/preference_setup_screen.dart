import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_animations.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';

class PreferenceSetupScreen extends StatelessWidget {
  const PreferenceSetupScreen({super.key});

  Future<void> _complete(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prefSetupDone', true);
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        final isDark = themeProvider.isDarkMode;
        final isTurkish = languageProvider.currentLanguage == 'tr';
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
              child: Padding(
                padding: AppSpacing.paddingXXL,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isTurkish ? 'Tercihlerinizi Seçin' : 'Select Your Preferences',
                      style: AppTypography.displayMedium.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      isTurkish 
                          ? 'Devam etmeden önce dil ve tema seçeneklerini belirleyin.'
                          : 'Before proceeding, determine your language and theme options.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),

                    _SettingCard(
                      title: isTurkish ? 'Tema' : 'Theme',
                      subtitle: isDark 
                          ? (isTurkish ? 'Koyu Tema aktif' : 'Dark Theme active')
                          : (isTurkish ? 'Açık Tema aktif' : 'Light Theme active'),
                      leading: Icon(
                        isDark ? Icons.dark_mode : Icons.light_mode,
                        color: Colors.white,
                      ),
                      trailing: Switch(
                        value: isDark,
                        onChanged: (_) => themeProvider.toggleTheme(),
                        activeThumbColor: Colors.white,
                        activeTrackColor: Colors.white.withOpacity(0.5),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    _SettingCard(
                      title: isTurkish ? 'Dil' : 'Language',
                      subtitle: isTurkish ? 'Türkçe' : 'English',
                      leading: const Icon(Icons.language, color: Colors.white),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LanguageChip(
                            label: 'TR',
                            isSelected: languageProvider.currentLanguage == 'tr',
                            onTap: () => languageProvider.setLanguage('tr'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _LanguageChip(
                            label: 'EN',
                            isSelected: languageProvider.currentLanguage == 'en',
                            onTap: () => languageProvider.setLanguage('en'),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    PrimaryButton(
                      text: isTurkish ? 'Devam Et' : 'Continue',
                      onPressed: () => _complete(context),
                      icon: Icons.arrow_forward_rounded,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget leading;
  final Widget trailing;

  const _SettingCard({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Center(child: leading),
          ),
          const SizedBox(width: AppSpacing.md),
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
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected 
              ? Colors.white 
              : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(isSelected ? 1.0 : 0.3),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isSelected 
                ? Theme.of(context).colorScheme.primary
                : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}


