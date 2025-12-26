import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Yardım',
        showBackButton: true,
        centerTitle: true,
      ),
      body: ScreenWrapper(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Introduction
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.help_outline_rounded,
                        color: colors.primary,
                        size: 28,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Nasıl Yardımcı Olabiliriz?',
                        style: AppTypography.headingLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Uygulamamızı kullanırken karşılaştığınız sorunlar için aşağıdaki sık sorulan sorulara göz atabilir veya bizimle iletişime geçebilirsiniz.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // FAQ Section
            Text(
              'Sık Sorulan Sorular',
              style: AppTypography.headingMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            _buildFAQItem(
              question: 'Nasıl randevu oluşturabilirim?',
              answer:
                  'Ana sayfadan "Yeni Randevu" butonuna tıklayarak randevu oluşturabilirsiniz. Randevu detaylarını girdikten sonra kullanıcıları seçip randevu talebinizi gönderebilirsiniz.',
              colors: colors,
            ),

            const SizedBox(height: AppSpacing.lg),

            _buildFAQItem(
              question: 'Profil fotoğrafımı nasıl değiştirebilirim?',
              answer:
                  'Profil ekranınıza giderek profil fotoğrafınıza tıklayın. Galeriden yeni bir fotoğraf seçebilir veya Google hesabınızdaki fotoğrafı senkronize edebilirsiniz.',
              colors: colors,
            ),

            const SizedBox(height: AppSpacing.lg),

            _buildFAQItem(
              question: 'Takip isteklerimi nasıl yönetebilirim?',
              answer:
                  'Bildirimler ekranından gelen takip isteklerini kabul edebilir veya reddedebilirsiniz. Ayrıca profil ayarlarınızdan hesabınızı özel yapabilirsiniz.',
              colors: colors,
            ),

            const SizedBox(height: AppSpacing.lg),

            _buildFAQItem(
              question: 'E-posta doğrulaması nasıl yapılır?',
              answer:
                  'Kayıt olduktan sonra e-posta adresinize bir doğrulama linki gönderilir. Bu linke tıklayarak hesabınızı doğrulayabilirsiniz. Ayarlar ekranından doğrulama e-postasını tekrar gönderebilirsiniz.',
              colors: colors,
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Contact Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.contact_support_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'İletişim',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Sorunuz yanıtlanmadı mı? Destek ekibimizle iletişime geçin.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/support');
                      },
                      icon: const Icon(Icons.support_agent_rounded),
                      label: const Text('Destek Sayfasına Git'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                          horizontal: AppSpacing.xl,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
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

  Widget _buildFAQItem({
    required String question,
    required String answer,
    required AppColors colors,
  }) {
    return BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.question_answer_rounded,
                color: colors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  question,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Text(
              answer,
              style: AppTypography.bodyMedium.copyWith(
                color: colors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
