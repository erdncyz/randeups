import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/theme_provider.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Hakkında',
        showBackButton: true,
        centerTitle: true,
      ),
      body: ScreenWrapper(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Logo and Name
            Center(
              child: Column(
                children: [
                  Image.asset(
                    'logo/randeups_logo.png',
                    width: 200,
                    height: 80,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Versiyon 1.0.0',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),

            // About the App
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Uygulama Hakkında',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Randevu Uygulaması, kullanıcıların birbirleriyle kolayca randevu oluşturmasını ve yönetmesini sağlayan modern bir platformdur. Kullanıcı dostu arayüzü ve güçlü özellikleriyle randevu süreçlerinizi kolaylaştırır.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Features
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Özellikler',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildFeatureItem(
                    icon: Icons.calendar_today_rounded,
                    title: 'Randevu Yönetimi',
                    description: 'Kolayca randevu oluşturun ve yönetin',
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildFeatureItem(
                    icon: Icons.people_rounded,
                    title: 'Kullanıcı Takibi',
                    description: 'Diğer kullanıcıları takip edin ve keşfedin',
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildFeatureItem(
                    icon: Icons.notifications_rounded,
                    title: 'Anlık Bildirimler',
                    description: 'Randevu ve takip istekleri için bildirim alın',
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildFeatureItem(
                    icon: Icons.dark_mode_rounded,
                    title: 'Karanlık Mod',
                    description: 'Gözlerinizi yormayan karanlık tema desteği',
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Developer Info
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.code_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Geliştirici',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Bu uygulama Flutter framework kullanılarak geliştirilmiştir.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    '© 2024 Randevu Uygulaması. Tüm hakları saklıdır.',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Legal Links
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.gavel_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Yasal',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildLegalLink(
                    title: 'Kullanım Koşulları',
                    onTap: () {
                      // Navigate to terms of service
                    },
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildLegalLink(
                    title: 'Gizlilik Politikası',
                    onTap: () {
                      // Navigate to privacy policy
                    },
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildLegalLink(
                    title: 'Lisans Bilgileri',
                    onTap: () {
                      showLicensePage(
                        context: context,
                        applicationName: 'Randevu Uygulaması',
                        applicationVersion: '1.0.0',
                        applicationIcon: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [colors.primary, colors.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            size: 30,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
    required AppColors colors,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 20,
            color: colors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegalLink({
    required String title,
    required VoidCallback onTap,
    required AppColors colors,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
