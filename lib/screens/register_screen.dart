import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/auth_service.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/components/buttons/secondary_button.dart';
import '../design_system/components/inputs/text_field_widget.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_animations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  bool _isEmailLoading = false;
  bool _isGoogleLoading = false;
  bool _isAppleLoading = false;
  bool _agreedToTerms = false;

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

    _scaleController = AnimationController(
      duration: AppAnimations.slowest,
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

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _fadeController.forward();
    Future.delayed(AppAnimations.staggerDelay, () {
      _slideController.forward();
    });
    Future.delayed(AppAnimations.fadeIn, () {
      _scaleController.forward();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lütfen Kullanım Koşulları ve Gizlilik Politikasını kabul edin.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isEmailLoading = true;
    });

    try {
      await _authService.registerWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
        _nameController.text.trim(),
      );

      if (mounted) {
        // Show success dialog with auto-login
        _showSuccessDialog();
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
          _isEmailLoading = false;
        });
      }
    }
  }

  Future<void> _registerWithGoogle() async {
    setState(() {
      _isGoogleLoading = true;
    });

    try {
      await _authService.signInWithGoogle();

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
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
          _isGoogleLoading = false;
        });
      }
    }
  }

  Future<void> _registerWithApple() async {
    setState(() {
      _isAppleLoading = true;
    });

    try {
      await _authService.signInWithApple();

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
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
          _isAppleLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: colors.success,
                size: 28,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Kayıt Başarılı!',
                  style: AppTypography.headingLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hesabınız başarıyla oluşturuldu! E-posta adresinizi doğrulamak için e-posta kutunuzu kontrol edin.',
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: AppSpacing.paddingLG,
                decoration: BoxDecoration(
                  color: colors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.info.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: colors.info,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Otomatik giriş yapmak için "Giriş Yap" butonuna tıklayın.',
                        style: AppTypography.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'İptal',
                style: AppTypography.labelLarge.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  // Auto-login
                  await _authService.signInWithEmailAndPassword(
                    _emailController.text.trim(),
                    _passwordController.text,
                  );
                  Navigator.of(context).pop();
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/dashboard');
                  }
                } catch (e) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Otomatik giriş başarısız: ${e.toString()}'),
                      backgroundColor: colors.warning,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.success,
                foregroundColor: isDark ? colors.textPrimary : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Giriş Yap',
                style: AppTypography.labelLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      backgroundColor: colors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    colors.background,
                    colors.surface,
                    colors.background,
                  ]
                : [
                    colors.background,
                    colors.surface,
                    colors.background,
                  ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: AppSpacing.screenPadding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: IntrinsicHeight(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: AppSpacing.xl),

                          // Back Button
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: colors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: IconButton(
                                    onPressed: () => Navigator.pop(context),
                                    icon: Icon(
                                      Icons.arrow_back_ios_rounded,
                                      color: colors.textPrimary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.huge),

                          // App Icon
                          ScaleTransition(
                            scale: _scaleAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Image.asset(
                                'icons/randeups_icon.png',
                                width: 120,
                                height: 120,
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.lg),

                          // Tagline
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Column(
                                children: [
                                  Text(
                                    'Planla. Takip Et. Rahatla.',
                                    style: AppTypography.headingMedium.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    'Hayatın hızına yetişmek için ihtiyacın olan tek takvim asistanı.',
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.xxl),

                          // Title
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Text(
                                languageProvider.getText('register_title_with_emoji'),
                                style: AppTypography.displayMedium.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.sm),

                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Text(
                                languageProvider.getText('register_subtitle_create'),
                                style: AppTypography.bodyLarge.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.huge),

                          // Form
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Column(
                                children: [
                                  TextFieldWidget(
                                    controller: _nameController,
                                    label: languageProvider.getText('name'),
                                    hint: languageProvider.getText('name'),
                                    prefixIcon: Icon(
                                      Icons.person_outlined,
                                      color: colors.textTertiary,
                                      size: 20,
                                    ),
                                  ),
                                  
                                  const SizedBox(height: AppSpacing.lg),
                                  
                                  TextFieldWidget(
                                    controller: _emailController,
                                    label: languageProvider.getText('email_address'),
                                    hint: languageProvider.getText('email_address'),
                                    keyboardType: TextInputType.emailAddress,
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      color: colors.textTertiary,
                                      size: 20,
                                    ),
                                  ),
                                  
                                  const SizedBox(height: AppSpacing.lg),
                                  
                                  TextFieldWidget(
                                    controller: _passwordController,
                                    label: languageProvider.getText('password'),
                                    hint: languageProvider.getText('password'),
                                    obscureText: true,
                                    showPasswordToggle: true,
                                    prefixIcon: Icon(
                                      Icons.lock_outlined,
                                      color: colors.textTertiary,
                                      size: 20,
                                    ),
                                  ),
                                  
                                  const SizedBox(height: AppSpacing.lg),
                                  
                                  TextFieldWidget(
                                    controller: _confirmPasswordController,
                                    label: languageProvider.getText('password_repeat'),
                                    hint: languageProvider.getText('password_repeat'),
                                    obscureText: true,
                                    showPasswordToggle: true,
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      color: colors.textTertiary,
                                      size: 20,
                                    ),
                                  ),
                                  
                                  const SizedBox(height: AppSpacing.lg),
                                  
                                  // Terms and Conditions Checkbox
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: Checkbox(
                                          value: _agreedToTerms,
                                          onChanged: (value) {
                                            setState(() {
                                              _agreedToTerms = value ?? false;
                                            });
                                          },
                                          activeColor: colors.primary,
                                          checkColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _agreedToTerms = !_agreedToTerms;
                                            });
                                          },
                                          child: Text(
                                            'Kullanım Koşullarını ve Gizlilik Politikasını kabul ediyorum. Ayrıca, uygunsuz ve hakaret içeren içeriklere tolerans gösterilmeyeceğini anlıyorum.',
                                            style: AppTypography.bodySmall.copyWith(
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  const SizedBox(height: AppSpacing.xxl),
                                  
                                  PrimaryButton(
                                    text: _isEmailLoading
                                        ? languageProvider.getText('register_loading')
                                        : languageProvider.getText('register'),
                                    onPressed: _register,
                                    isLoading: _isEmailLoading,
                                    width: double.infinity,
                                  ),
                                  
                                  const SizedBox(height: AppSpacing.xl),
                                  
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          color: colors.border,
                                        ),
                                      ),
                                      Padding(
                                        padding: AppSpacing.horizontalLG,
                                        child: Text(
                                          languageProvider.getText('or'),
                                          style: AppTypography.bodyMedium.copyWith(
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          color: colors.border,
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  const SizedBox(height: AppSpacing.xl),
                                  
                                  SecondaryButton(
                                    text: _isGoogleLoading
                                        ? languageProvider.getText('register_loading')
                                        : languageProvider.getText('google_register'),
                                    onPressed: _registerWithGoogle,
                                    isLoading: _isGoogleLoading,
                                    icon: Icons.g_mobiledata,
                                    width: double.infinity,
                                  ),

                                  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    SecondaryButton(
                                      text: _isAppleLoading
                                          ? languageProvider.getText('register_loading')
                                          : 'Apple ile Kayıt Ol',
                                      onPressed: _registerWithApple,
                                      isLoading: _isAppleLoading,
                                      icon: Icons.apple,
                                      width: double.infinity,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.xxl),

                          // Login Link
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${languageProvider.getText('already_have_account')} ',
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () =>
                                        Navigator.pushNamed(context, '/login'),
                                    child: Text(
                                      languageProvider.getText('sign_in_link'),
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSpacing.huge),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
