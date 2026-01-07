import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/cards/user_card.dart';
import '../design_system/components/inputs/text_field_widget.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/feedback/empty_state.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_animations.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _users = [];
  bool _isLoading = true;
  String _searchQuery = '';
  List<String> _followingUsers = [];
  List<String> _blockedUsers = [];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: AppAnimations.fadeIn,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.easeOut,
    ));

    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _authService.getAllUsers();
      final currentUser = await _authService.getCurrentUserProfile();

      if (mounted) {
        setState(() {
          _users = users;
          _followingUsers = currentUser.following;
          _blockedUsers = currentUser.blockedUsers;
          _isLoading = false;
        });
        _animationController.forward();
      }
    } catch (e) {
      print('Error loading users: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kullanıcılar yüklenemedi: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _toggleFollow(UserModel user) async {
    try {
      if (_followingUsers.contains(user.id)) {
        await _authService.unfollowUser(user.id);
        if (mounted) {
          setState(() {
            _followingUsers.remove(user.id);
          });
        }
      } else {
        await _authService.followUser(user.id);
        if (mounted) {
          setState(() {
            _followingUsers.add(user.id);
          });
        }
      }
    } catch (e) {
      print('Follow/Unfollow error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  List<UserModel> get _filteredUsers {
    // Filter out current user
    final currentUserId = _authService.currentUser?.uid;
    var filteredList =
        _users.where((user) => user.id != currentUserId && !_blockedUsers.contains(user.id)).toList();

    // Apply search filter if query is not empty
    if (_searchQuery.isNotEmpty) {
      filteredList = filteredList.where((user) {
        return user.displayName
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (user.bio?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                false) ||
            user.interests.any((interest) =>
                interest.toLowerCase().contains(_searchQuery.toLowerCase()));
      }).toList();
    }

    return filteredList;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Kullanıcıları Keşfet',
        showBackButton: true,
      ),
      body: ListScreenWrapper(
        isLoading: _isLoading,
        loadingMessage: 'Kullanıcılar yükleniyor...',
        onRefresh: _loadUsers,
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: TextFieldWidget(
                    controller: _searchController,
                    hint: 'İsim, biyografi veya ilgi alanlarına göre ara...',
                    prefixIcon: Icon(
                      Icons.search,
                      color: colors.primary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: colors.textTertiary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
              ),
            ),

            // User count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${_filteredUsers.length} kullanıcı bulundu',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),

            // Users List
            Expanded(
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _filteredUsers.isEmpty
                      ? EmptyState(
                          icon: _searchQuery.isEmpty
                              ? Icons.people_outline
                              : Icons.search_off,
                          title: _searchQuery.isEmpty
                              ? 'Henüz kullanıcı yok'
                              : 'Sonuç bulunamadı',
                          message: _searchQuery.isEmpty
                              ? 'Kullanıcılar katıldıklarında burada görünecek'
                              : 'Arama terimlerinizi değiştirmeyi deneyin',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: _filteredUsers.length,
                          // Add cache extent for better scrolling performance
                          cacheExtent: 100,
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            final isFollowing =
                                _followingUsers.contains(user.id);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: UserCard(
                                user: user,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/profile',
                                    arguments: user.id,
                                  );
                                },
                                trailing: IconButton(
                                  onPressed: () => _toggleFollow(user),
                                  icon: Icon(
                                    isFollowing
                                        ? Icons.check_circle
                                        : Icons.person_add,
                                    color: isFollowing
                                        ? Colors.green
                                        : const Color(0xFF667eea),
                                    size: 28,
                                  ),
                                  tooltip: isFollowing ? 'Takipte' : 'Takip Et',
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
