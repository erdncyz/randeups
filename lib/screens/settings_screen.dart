import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_animations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isEmailVerified = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final userData = await _authService.getUserData(user.uid);
        if (userData != null) {
          setState(() {
            _currentUser = userData;
            _isEmailVerified = userData.emailVerified;
          });
        }
      }
    } catch (e) {
      print('Kullanıcı bilgileri yüklenemedi: $e');
    }
  }

  Future<void> _checkEmailVerification() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final isVerified = await _authService.isEmailVerified();
      if (isVerified && _currentUser != null) {
        await _authService.updateEmailVerificationStatus(
            _currentUser!.id, true);
        setState(() {
          _isEmailVerified = true;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  Provider.of<LanguageProvider>(context, listen: false)
                      .getText('email_verified')),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.sendEmailVerification();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Provider.of<LanguageProvider>(context, listen: false)
                .getText('verification_sent')),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteAccount() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    // Show confirmation dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.getText('delete_account_title') ?? 'Hesabı Sil'),
        content: Text(languageProvider.getText('delete_account_confirm') ?? 
            'Hesabınızı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz ve tüm verileriniz kalıcı olarak silinecektir.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(languageProvider.getText('cancel') ?? 'İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(languageProvider.getText('delete') ?? 'Sil'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.deleteAccount();
      
      if (mounted) {
        // Navigate to login screen and clear stack
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(languageProvider.getText('account_deleted') ?? 'Hesabınız başarıyla silindi.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Ayarlar',
        showBackButton: true,
        centerTitle: true,
      ),
      body: ScreenWrapper(
        child: Column(
          children: [
            // Profile Section
            if (_currentUser != null)
              BaseCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/profile');
                      },
                      child: Row(
                        children: [
                          _currentUser!.photoURL != null
                              ? CircleAvatar(
                                  radius: 30,
                                  backgroundColor:
                                      colors.primary.withValues(alpha: 0.1),
                                  child: ClipOval(
                                    child: Image.network(
                                      _currentUser!.photoURL!,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null)
                                          return child;
                                        return Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      colors.primary),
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
                                        print('Settings photo error: $error');
                                        print(
                                            'Photo URL: ${_currentUser!.photoURL}');
                                        return Icon(
                                          Icons.person_rounded,
                                          size: 30,
                                          color: colors.primary,
                                        );
                                      },
                                    ),
                                  ),
                                )
                              : CircleAvatar(
                                  radius: 30,
                                  backgroundColor:
                                      colors.primary.withValues(alpha: 0.1),
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 30,
                                    color: colors.primary,
                                  ),
                                ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _currentUser!.displayName,
                                  style: AppTypography.headingMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  _currentUser!.email,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: colors.textTertiary,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Email Verification Status
                    Container(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: _isEmailVerified
                            ? colors.success.withValues(alpha: 0.1)
                            : colors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isEmailVerified
                              ? colors.success.withValues(alpha: 0.3)
                              : colors.warning.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isEmailVerified
                                ? Icons.verified_rounded
                                : Icons.warning_rounded,
                            color: _isEmailVerified
                                ? colors.success
                                : colors.warning,
                            size: 24,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isEmailVerified
                                      ? languageProvider
                                          .getText('email_verified')
                                      : languageProvider
                                          .getText('email_not_verified'),
                                  style: AppTypography.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  _isEmailVerified
                                      ? languageProvider
                                          .getText('email_verified_desc')
                                      : languageProvider
                                          .getText('email_not_verified_desc'),
                                  style: AppTypography.bodySmall.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (!_isEmailVerified) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          text: languageProvider.getText('resend_verification'),
                          onPressed: _isLoading
                              ? null
                              : () => _resendVerificationEmail(),
                          icon: Icons.email_outlined,
                          height: 44,
                          isLoading: _isLoading,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            if (_currentUser != null) const SizedBox(height: AppSpacing.xxl),

            // Language Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.language_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        languageProvider.getText('select_language'),
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // System Language Option
                  _buildLanguageOption(
                    language: 'system',
                    flag: '🌐',
                    name: 'Sistem Dili',
                    isSelected: languageProvider.useSystemLanguage,
                    onTap: () {
                      languageProvider.setUseSystemLanguage(true);
                    },
                    colors: colors,
                    fullWidth: true,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  Row(
                    children: [
                      Expanded(
                        child: _buildLanguageOption(
                          language: 'tr',
                          flag: '🇹🇷',
                          name: languageProvider.getText('turkish'),
                          isSelected: !languageProvider.useSystemLanguage &&
                              languageProvider.currentLanguage == 'tr',
                          onTap: () {
                            languageProvider.setUseSystemLanguage(false);
                            languageProvider.setLanguage('tr');
                          },
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: _buildLanguageOption(
                          language: 'en',
                          flag: '🇺🇸',
                          name: languageProvider.getText('english'),
                          isSelected: !languageProvider.useSystemLanguage &&
                              languageProvider.currentLanguage == 'en',
                          onTap: () {
                            languageProvider.setUseSystemLanguage(false);
                            languageProvider.setLanguage('en');
                          },
                          colors: colors,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Theme Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.palette_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        languageProvider.getText('select_theme'),
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // System Theme Option
                  _buildThemeOption(
                    icon: Icons.brightness_auto_rounded,
                    name: 'Sistem Teması',
                    isSelected: themeProvider.useSystemTheme,
                    onTap: () {
                      themeProvider.setUseSystemTheme(true);
                    },
                    colors: colors,
                    fullWidth: true,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  Row(
                    children: [
                      Expanded(
                        child: _buildThemeOption(
                          icon: Icons.light_mode_rounded,
                          name: languageProvider.getText('light_mode'),
                          isSelected: !themeProvider.useSystemTheme && !isDark,
                          onTap: () {
                            themeProvider.setUseSystemTheme(false);
                            if (isDark) themeProvider.toggleTheme();
                          },
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: _buildThemeOption(
                          icon: Icons.dark_mode_rounded,
                          name: languageProvider.getText('dark_mode'),
                          isSelected: !themeProvider.useSystemTheme && isDark,
                          onTap: () {
                            themeProvider.setUseSystemTheme(false);
                            if (!isDark) themeProvider.toggleTheme();
                          },
                          colors: colors,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Other Settings
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.settings_rounded,
                        color: colors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Diğer Ayarlar',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSettingItem(
                    icon: Icons.privacy_tip_rounded,
                    title: 'Gizlilik Ayarları',
                    subtitle: 'Profil gizliliği, mesaj ve takip izinleri',
                    onTap: () {
                      Navigator.pushNamed(context, '/privacy-settings');
                    },
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSettingItem(
                    icon: Icons.help_rounded,
                    title: 'Yardım',
                    subtitle: 'Yardım ve destek',
                    onTap: () {
                      Navigator.pushNamed(context, '/help');
                    },
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSettingItem(
                    icon: Icons.support_agent_rounded,
                    title: 'Destek',
                    subtitle: 'Bizimle iletişime geçin',
                    onTap: () {
                      Navigator.pushNamed(context, '/support');
                    },
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSettingItem(
                    icon: Icons.info_rounded,
                    title: 'Hakkında',
                    subtitle: 'Uygulama bilgileri',
                    onTap: () {
                      Navigator.pushNamed(context, '/about');
                    },
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.huge),

            // Logout Button
            PrimaryButton(
              text: 'Çıkış Yap',
              onPressed: () async {
                try {
                  await _authService.signOut();
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(e.toString().replaceAll('Exception: ', '')),
                        backgroundColor: colors.error,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  }
                }
              },
              icon: Icons.logout_rounded,
              width: double.infinity,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Delete Account Button
            TextButton(
              onPressed: _isLoading ? null : _deleteAccount,
              style: TextButton.styleFrom(
                foregroundColor: colors.error,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.delete_forever_rounded, size: 20, color: colors.error,),
                   const SizedBox(width: 8),
                   Text(
                    languageProvider.getText('delete_account') ?? 'Hesabımı Sil',
                    style: AppTypography.labelLarge.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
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

  Widget _buildLanguageOption({
    required String language,
    required String flag,
    required String name,
    required bool isSelected,
    required VoidCallback onTap,
    required AppColors colors,
    bool fullWidth = false,
  }) {
    return AnimatedContainer(
      duration: AppAnimations.fast,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? colors.primary : colors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: fullWidth
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      name,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : Column(
                  children: [
                    Text(
                      flag,
                      style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required IconData icon,
    required String name,
    required bool isSelected,
    required VoidCallback onTap,
    required AppColors colors,
    bool fullWidth = false,
  }) {
    return AnimatedContainer(
      duration: AppAnimations.fast,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? colors.primary : colors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: fullWidth
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 24,
                      color: isSelected ? colors.primary : colors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      name,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(
                      icon,
                      size: 32,
                      color: isSelected ? colors.primary : colors.textSecondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      name,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required AppColors colors,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.border,
          ),
        ),
        child: Row(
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
            const SizedBox(width: AppSpacing.lg),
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
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
