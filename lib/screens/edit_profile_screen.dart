import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();

  // Clean Google photo URL
  String? _cleanPhotoUrl(String? photoUrl) {
    if (photoUrl == null || photoUrl.isEmpty) return null;

    try {
      final uri = Uri.parse(photoUrl);
      if (uri.host.contains('googleusercontent.com')) {
        // Remove all size parameters
        String cleanUrl = photoUrl;
        if (cleanUrl.contains('=')) {
          cleanUrl = cleanUrl.substring(0, cleanUrl.indexOf('='));
        }
        return '$cleanUrl=s400-c';
      }
      return photoUrl;
    } catch (e) {
      return photoUrl;
    }
  }

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _bioController = TextEditingController();

  UserModel? _user;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = await _authService.getCurrentUserProfile();
      setState(() {
        _user = user;
        _nameController.text = user.displayName;
        _bioController.text = user.bio ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      try {
        setState(() => _isSaving = true);
        await _authService.updateProfilePhoto(File(image.path));
        await _loadUserProfile();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Profil fotoğrafı güncellendi'),
                backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Hata: ${e.toString()}'),
                backgroundColor: Colors.red),
          );
        }
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _authService.updateUserProfile(
        displayName: _nameController.text.trim(),
        bio: _bioController.text.trim(),
        interests: _user?.interests,
        socialMediaLinks: _user?.socialMediaLinks,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Profil güncellendi'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Hata: ${e.toString()}'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showInterestsDialog(AppColors colors) {
    final controller = TextEditingController();
    final currentInterests = List<String>.from(_user?.interests ?? []);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: colors.surface,
          title: Text('İlgi Alanları',
              style: TextStyle(color: colors.textPrimary)),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  style: TextStyle(color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'İlgi alanı ekle',
                    hintStyle: TextStyle(color: colors.textTertiary),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.add, color: colors.primary),
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          setDialogState(() {
                            currentInterests.add(controller.text.trim());
                            controller.clear();
                          });
                        }
                      },
                    ),
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      setDialogState(() {
                        currentInterests.add(value.trim());
                        controller.clear();
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                if (currentInterests.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: currentInterests.map((interest) {
                      return Chip(
                        label: Text(interest),
                        deleteIcon: Icon(Icons.close, size: 18),
                        onDeleted: () {
                          setDialogState(() {
                            currentInterests.remove(interest);
                          });
                        },
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  Text('İptal', style: TextStyle(color: colors.textSecondary)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _user = _user?.copyWith(interests: currentInterests);
                });
                Navigator.pop(context);
              },
              child: Text('Kaydet', style: TextStyle(color: colors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSocialLinksDialog(AppColors colors) {
    final controller = TextEditingController();
    final currentLinks = List<String>.from(_user?.socialMediaLinks ?? []);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: colors.surface,
          title: Text('Sosyal Medya Linkleri',
              style: TextStyle(color: colors.textPrimary)),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  style: TextStyle(color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Link ekle (https://...)',
                    hintStyle: TextStyle(color: colors.textTertiary),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.add, color: colors.primary),
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          setDialogState(() {
                            currentLinks.add(controller.text.trim());
                            controller.clear();
                          });
                        }
                      },
                    ),
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      setDialogState(() {
                        currentLinks.add(value.trim());
                        controller.clear();
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                if (currentLinks.isNotEmpty)
                  ...currentLinks.map((link) {
                    return ListTile(
                      dense: true,
                      leading:
                          Icon(Icons.link, color: colors.primary, size: 20),
                      title: Text(
                        link,
                        style:
                            TextStyle(color: colors.textPrimary, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: colors.error, size: 20),
                        onPressed: () {
                          setDialogState(() {
                            currentLinks.remove(link);
                          });
                        },
                      ),
                    );
                  }).toList(),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  Text('İptal', style: TextStyle(color: colors.textSecondary)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _user = _user?.copyWith(socialMediaLinks: currentLinks);
                });
                Navigator.pop(context);
              },
              child: Text('Kaydet', style: TextStyle(color: colors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close, color: colors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('Profili Düzenle',
              style: AppTypography.headingMedium
                  .copyWith(color: colors.textPrimary)),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [
                      colors.background,
                      colors.background,
                    ]
                  : [
                      const Color(0xFFE8E8EA),
                      const Color(0xFFD4C5F9),
                    ],
            ),
          ),
          child:
              Center(child: CircularProgressIndicator(color: colors.primary)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: colors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Profili Düzenle',
            style: AppTypography.headingMedium
                .copyWith(color: colors.textPrimary)),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: colors.primary),
                  )
                : Text(
                    'Bitti',
                    style: AppTypography.labelLarge.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    colors.background,
                    colors.background,
                  ]
                : [
                    const Color(0xFFE8E8EA),
                    const Color(0xFFD4C5F9),
                  ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: AppSpacing.lg),

              // Profile Photo
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: ClipOval(
                          child: _user?.photoURL != null &&
                                  _user!.photoURL!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: _cleanPhotoUrl(_user!.photoURL) ??
                                      _user!.photoURL!,
                                  fit: BoxFit.cover,
                                  width: 90,
                                  height: 90,
                                  placeholder: (context, url) => Container(
                                    color: colors.surfaceVariant,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: colors.primary,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) {
                                    print('Edit profile photo error: $error');
                                    print('Photo URL: $url');
                                    return Container(
                                      color: colors.surfaceVariant,
                                      child: Icon(Icons.person,
                                          size: 45, color: colors.textTertiary),
                                    );
                                  },
                                )
                              : Container(
                                  color: colors.surfaceVariant,
                                  child: Icon(Icons.person,
                                      size: 45, color: colors.textTertiary),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              Center(
                child: TextButton(
                  onPressed: _pickImage,
                  child: Text(
                    'Profil fotoğrafını değiştir',
                    style: AppTypography.labelLarge.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Form Fields
              _buildTextField(
                controller: _nameController,
                label: 'İsim',
                colors: colors,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'İsim gerekli';
                  }
                  return null;
                },
              ),

              _buildTextField(
                controller: _bioController,
                label: 'Biyografi',
                colors: colors,
                maxLines: 3,
                maxLength: 150,
              ),

              const SizedBox(height: AppSpacing.lg),

              // Additional Options
              _buildListTile(
                title: 'İlgi Alanları',
                subtitle: _user?.interests.isEmpty ?? true
                    ? 'Ekle'
                    : _user!.interests.join(', '),
                colors: colors,
                onTap: () => _showInterestsDialog(colors),
              ),

              _buildListTile(
                title: 'Sosyal Medya Linkleri',
                subtitle: _user?.socialMediaLinks.isEmpty ?? true
                    ? 'Ekle'
                    : '${_user!.socialMediaLinks.length} link',
                colors: colors,
                onTap: () => _showSocialLinksDialog(colors),
              ),

              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required AppColors colors,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: colors.border.withValues(alpha: 0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: maxLines > 1 ? AppSpacing.md : AppSpacing.sm),
          child: Row(
            crossAxisAlignment: maxLines > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                child: Padding(
                  padding: EdgeInsets.only(top: maxLines > 1 ? 4 : 0),
                  child: Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  maxLines: maxLines,
                  maxLength: maxLength,
                  validator: validator,
                  style: AppTypography.bodyMedium
                      .copyWith(color: colors.textPrimary),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: label,
                    hintStyle: AppTypography.bodyMedium
                        .copyWith(color: colors.textTertiary),
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(
                      vertical: maxLines > 1 ? 4 : 0,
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

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required AppColors colors,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: colors.border.withValues(alpha: 0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: Text(
                    subtitle,
                    style: AppTypography.bodyMedium
                        .copyWith(color: colors.textPrimary),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(Icons.chevron_right, color: colors.textTertiary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
