import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/components/buttons/secondary_button.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_animations.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId; // null ise kendi profilimiz
  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  UserModel? _user;
  Stream<UserModel?>? _userStream;
  StreamSubscription<UserModel?>? _userSubscription;
  bool _isLoading = true;
  bool _isFollowing = false;
  bool _isOwnProfile = false;
  bool _hasFollowRequestSent = false;
  bool _hasFollowRequestReceived = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _isOwnProfile = widget.userId == null;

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
    _userSubscription?.cancel();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      final userId = widget.userId ?? _authService.currentUser?.uid;
      print('Loading profile for userId: $userId');
      if (userId != null) {
        _userStream = _authService.streamUser(userId);
        _userSubscription = _userStream!.listen((user) {
          if (!mounted) return;
          print(
              'User loaded: ${user?.displayName}, ID: ${user?.id}, Email: ${user?.email}, PhotoURL: ${user?.photoURL}');
          setState(() {
            _user = user;
            _isLoading = false;
          });
          if (!_isOwnProfile) {
            _checkFollowStatus();
          }
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading profile: $e');
      setState(() {
        _isLoading = false;
      });
    }

    _fadeController.forward();
    Future.delayed(AppAnimations.staggerDelay, () {
      _slideController.forward();
    });
  }

  Future<void> _checkFollowStatus() async {
    if (_user != null && !_isOwnProfile) {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        final isFollowing = await _authService.isFollowingUser(_user!.id);
        final hasFollowRequestSent =
            await _authService.hasFollowRequestSent(_user!.id);
        final hasFollowRequestReceived =
            await _authService.hasFollowRequestFrom(_user!.id);

        setState(() {
          _isFollowing = isFollowing;
          _hasFollowRequestSent = hasFollowRequestSent;
          _hasFollowRequestReceived = hasFollowRequestReceived;
        });
      }
    }
  }

  Future<void> _toggleFollow() async {
    if (_user == null) return;

    try {
      if (_isFollowing) {
        await _authService.unfollowUser(_user!.id);
        setState(() {
          _isFollowing = false;
        });
      } else if (_hasFollowRequestSent) {
        await _authService.cancelFollowRequest(_user!.id);
        setState(() {
          _hasFollowRequestSent = false;
        });
      } else {
        await _authService.followUser(_user!.id);
        // Check if it was a direct follow or follow request
        final isFollowing = await _authService.isFollowingUser(_user!.id);
        final hasFollowRequestSent =
            await _authService.hasFollowRequestSent(_user!.id);

        setState(() {
          _isFollowing = isFollowing;
          _hasFollowRequestSent = hasFollowRequestSent;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleFollowRequest() async {
    if (_user == null) return;

    try {
      if (_hasFollowRequestReceived) {
        // Show dialog to accept/reject
        final result = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Takip İsteği'),
            content: Text(
                '${_user!.displayName} sizi takip etmek istiyor. Kabul ediyor musunuz?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Reddet'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Kabul Et'),
              ),
            ],
          ),
        );

        if (result != null) {
          if (result) {
            await _authService.acceptFollowRequest(_user!.id);
          } else {
            await _authService.rejectFollowRequest(_user!.id);
          }
          setState(() {
            _hasFollowRequestReceived = false;
            if (result) {
              _isFollowing = true;
            }
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      try {
        await _authService.updateProfilePhoto(File(image.path));
        _loadUserProfile(); // Reload profile
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fotoğraf yüklenemedi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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

    if (_user == null) {
      return Scaffold(
        body: ScreenWrapper(
          hasError: true,
          errorTitle: 'User Not Found',
          errorMessage: 'The user profile could not be found.',
          onRetry: () => Navigator.pop(context),
          child: const SizedBox.shrink(),
        ),
      );
    }

    return Scaffold(
      body: ScreenWrapper(
        scrollable: true,
        applyPadding: false,
        child: Column(
          children: [
            // Header with back button and edit button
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
                        if (_isOwnProfile)
                          Container(
                            decoration: BoxDecoration(
                              color: colors.surfaceVariant,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/edit-profile');
                              },
                              icon: Icon(
                                Icons.edit_rounded,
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

            // Profile Photo and Basic Info
            SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                    child: Column(
                      children: [
                        // Profile Photo
                        GestureDetector(
                          onTap: _isOwnProfile ? _pickImage : null,
                          child: Stack(
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [colors.primary, colors.secondary],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colors.primary.withValues(alpha: 0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: _user!.photoURL != null &&
                                          _user!.photoURL!.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: _user!.photoURL!,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              Container(
                                            color: colors.surfaceVariant,
                                            child: Icon(
                                              Icons.person,
                                              size: 60,
                                              color: colors.textTertiary,
                                            ),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              Icon(
                                            Icons.person,
                                            size: 60,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Icon(
                                          Icons.person,
                                          size: 60,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                              if (_isOwnProfile)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [colors.accent, colors.secondary],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.background,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: colors.accent.withValues(alpha: 0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.add,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xl),

                        // Name and Verification Status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _user!.displayName,
                              style: AppTypography.displayMedium.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            if (_user!.emailVerified)
                              Container(
                                margin: const EdgeInsets.only(left: AppSpacing.sm),
                                padding: const EdgeInsets.all(AppSpacing.xs),
                                decoration: BoxDecoration(
                                  color: colors.success,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.verified,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        // Email
                        Text(
                          _user!.email,
                          style: AppTypography.bodyLarge.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        // Follow/Unfollow Button
                        if (!_isOwnProfile) _buildFollowButton(colors),

                        const SizedBox(height: AppSpacing.xxl),

                        // Stats Row
                        BaseCard(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(
                                'Followers',
                                _user!.followers.length.toString(),
                                Icons.people,
                                colors,
                              ),
                              _buildStatItem(
                                'Following',
                                _user!.following.length.toString(),
                                Icons.person_add,
                                colors,
                              ),
                              _buildStatItem(
                                'Appointments',
                                '0', // TODO: Add appointment count
                                Icons.calendar_today,
                                colors,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxxl),

            // Bio Section
            if (_user!.bio != null && _user!.bio!.isNotEmpty)
              SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                      child: BaseCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: colors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'About',
                                  style: AppTypography.headingMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _user!.bio!,
                              style: AppTypography.bodyMedium.copyWith(
                                color: colors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

            if (_user!.bio != null && _user!.bio!.isNotEmpty)
              const SizedBox(height: AppSpacing.xl),

            // Interests Section
            if (_user!.interests.isNotEmpty)
              SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                      child: BaseCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.interests,
                                  color: colors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Interests',
                                  style: AppTypography.headingMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: _user!.interests.map((interest) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: colors.primary.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Text(
                                    interest,
                                    style: AppTypography.labelMedium.copyWith(
                                      color: colors.primary,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

            if (_user!.interests.isNotEmpty)
              const SizedBox(height: AppSpacing.xl),

            // Social Media Links
            if (_user!.socialMediaLinks.isNotEmpty)
              SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                      child: BaseCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.link,
                                  color: colors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Social Media',
                                  style: AppTypography.headingMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ..._user!.socialMediaLinks.map((link) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
                                          color: colors.primary,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

            const SizedBox(height: AppSpacing.huge),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, AppColors colors) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: colors.primary,
            size: 24,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          value,
          style: AppTypography.headingLarge.copyWith(
            color: colors.textPrimary,
          ),
        ),
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFollowButton(AppColors colors) {
    if (_hasFollowRequestReceived) {
      return PrimaryButton(
        text: 'Respond to Follow Request',
        onPressed: _handleFollowRequest,
        icon: Icons.person_add,
        width: double.infinity,
      );
    } else if (_isFollowing) {
      return SecondaryButton(
        text: 'Unfollow',
        onPressed: _toggleFollow,
        icon: Icons.person_remove,
        width: double.infinity,
      );
    } else if (_hasFollowRequestSent) {
      return SecondaryButton(
        text: 'Follow Request Sent',
        onPressed: _toggleFollow,
        icon: Icons.schedule,
        width: double.infinity,
      );
    } else {
      return PrimaryButton(
        text: 'Follow',
        onPressed: _toggleFollow,
        icon: Icons.person_add,
        width: double.infinity,
      );
    }
  }
}
