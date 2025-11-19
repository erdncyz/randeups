import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_animations.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _socialMediaController;
  
  UserModel? _user;
  bool _isLoading = true;
  bool _isSaving = false;
  List<String> _interests = [];
  List<String> _socialMediaLinks = [];
  
  final List<String> _availableInterests = [
    'Spor', 'Müzik', 'Kitap', 'Film', 'Yemek', 'Seyahat', 
    'Teknoloji', 'Sanat', 'Fotoğrafçılık', 'Dans', 'Yoga',
    'Fitness', 'Kahve', 'Çay', 'Doğa', 'Hayvanlar', 'Oyun',
    'Politika', 'Bilim', 'Tarih', 'Felsefe', 'Psikoloji'
  ];

  @override
  void initState() {
    super.initState();
    
    _nameController = TextEditingController();
    _bioController = TextEditingController();
    _socialMediaController = TextEditingController();
    
    _fadeController = AnimationController(
      duration: AppAnimations.screenFade,
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: AppAnimations.screenSlide,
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
    _fadeController.dispose();
    _slideController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    _socialMediaController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = await _authService.getCurrentUserProfile();
      setState(() {
        _user = user;
        _nameController.text = user.displayName;
        _bioController.text = user.bio ?? '';
        _interests = List.from(user.interests);
        _socialMediaLinks = List.from(user.socialMediaLinks);
        _isLoading = false;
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

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isSaving = true;
    });
    
    try {
      await _authService.updateUserProfile(
        displayName: _nameController.text.trim(),
        bio: _bioController.text.trim(),
        interests: _interests,
        socialMediaLinks: _socialMediaLinks,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profil başarıyla güncellendi!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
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
          _isSaving = false;
        });
      }
    }
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_interests.contains(interest)) {
        _interests.remove(interest);
      } else {
        if (_interests.length < 5) {
          _interests.add(interest);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('En fazla 5 ilgi alanı seçebilirsiniz'),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }
    });
  }

  void _addSocialMediaLink() {
    if (_socialMediaController.text.trim().isNotEmpty) {
      setState(() {
        _socialMediaLinks.add(_socialMediaController.text.trim());
        _socialMediaController.clear();
      });
    }
  }

  void _removeSocialMediaLink(int index) {
    setState(() {
      _socialMediaLinks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    
    if (_isLoading) {
      return Scaffold(
        body: ScreenWrapper(
          isLoading: true,
          loadingMessage: 'Loading profile...',
          child: const SizedBox.shrink(),
        ),
      );
    }

    return Scaffold(
      body: Form(
        key: _formKey,
        child: ScreenWrapper(
          scrollable: true,
          applyPadding: false,
          child: Column(
            children: [
              // Header
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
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
                        const Spacer(),
                        Text(
                          'Edit Profile',
                          style: AppTypography.headingLarge.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: _isSaving ? null : _saveProfile,
                            icon: _isSaving
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        colors.textPrimary,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.check_rounded,
                                    color: colors.textPrimary,
                                    size: 20,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Content
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name Field
                        Text(
                          'Full Name',
                          style: AppTypography.headingSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: _nameController,
                          style: AppTypography.bodyLarge.copyWith(
                            color: colors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter your full name',
                            hintStyle: AppTypography.bodyLarge.copyWith(
                              color: colors.textTertiary,
                            ),
                            prefixIcon: Icon(
                              Icons.person_outline,
                              color: colors.textSecondary,
                            ),
                            filled: true,
                            fillColor: colors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.primary, width: 1.5),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.error),
                            ),
                            contentPadding: const EdgeInsets.all(AppSpacing.lg),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Name is required';
                            }
                            if (value.length < 2) {
                              return 'Name must be at least 2 characters';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        // Bio Field
                        Text(
                          'About',
                          style: AppTypography.headingSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: _bioController,
                          maxLines: 4,
                          style: AppTypography.bodyLarge.copyWith(
                            color: colors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Write a short bio about yourself...',
                            hintStyle: AppTypography.bodyLarge.copyWith(
                              color: colors.textTertiary,
                            ),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(bottom: 60),
                              child: Icon(
                                Icons.info_outline,
                                color: colors.textSecondary,
                              ),
                            ),
                            filled: true,
                            fillColor: colors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.primary, width: 1.5),
                            ),
                            contentPadding: const EdgeInsets.all(AppSpacing.lg),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        // Interests Section
                        Text(
                          'Interests (${_interests.length}/5)',
                          style: AppTypography.headingSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        BaseCard(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: _availableInterests.map((interest) {
                              final isSelected = _interests.contains(interest);
                              return GestureDetector(
                                onTap: () => _toggleInterest(interest),
                                child: AnimatedContainer(
                                  duration: AppAnimations.fast,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.primary
                                        : colors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? colors.primary
                                          : colors.border,
                                    ),
                                  ),
                                  child: Text(
                                    interest,
                                    style: AppTypography.labelMedium.copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : colors.textPrimary,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        // Social Media Links Section
                        Text(
                          'Social Media Links',
                          style: AppTypography.headingSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        
                        // Add new link
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _socialMediaController,
                                style: AppTypography.bodyLarge.copyWith(
                                  color: colors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Add social media link',
                                  hintStyle: AppTypography.bodyLarge.copyWith(
                                    color: colors.textTertiary,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.link,
                                    color: colors.textSecondary,
                                  ),
                                  filled: true,
                                  fillColor: colors.surface,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: colors.border),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: colors.border),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: colors.primary, width: 1.5),
                                  ),
                                  contentPadding: const EdgeInsets.all(AppSpacing.lg),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Container(
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: _addSocialMediaLink,
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Existing links
                        if (_socialMediaLinks.isNotEmpty)
                          BaseCard(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              children: _socialMediaLinks.asMap().entries.map((entry) {
                                final index = entry.key;
                                final link = entry.value;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: colors.border,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.link,
                                        color: colors.textSecondary,
                                        size: 16,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          link,
                                          style: AppTypography.bodyMedium.copyWith(
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => _removeSocialMediaLink(index),
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: colors.error,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                        const SizedBox(height: AppSpacing.xxl),
                        
                        // Save Button
                        PrimaryButton(
                          text: 'Save Changes',
                          onPressed: _saveProfile,
                          isLoading: _isSaving,
                          width: double.infinity,
                          icon: Icons.check,
                        ),

                        const SizedBox(height: AppSpacing.huge),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
