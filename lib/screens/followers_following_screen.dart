import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/cards/user_card.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/feedback/empty_state.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_colors.dart';

class FollowersFollowingScreen extends StatefulWidget {
  final String userId;
  final int initialTab; // 0: Takipçiler, 1: Takip Edilenler

  const FollowersFollowingScreen({
    super.key,
    required this.userId,
    this.initialTab = 0,
  });

  @override
  State<FollowersFollowingScreen> createState() =>
      _FollowersFollowingScreenState();
}

class _FollowersFollowingScreenState extends State<FollowersFollowingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AuthService _authService = AuthService();

  UserModel? _user;
  List<UserModel> _followers = [];
  List<UserModel> _following = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final user = await _authService.getUserProfile(widget.userId);
      final allUsers = await _authService.getAllUsers();

      // Filter followers and following
      final followers =
          allUsers.where((u) => user.followers.contains(u.id)).toList();
      final following =
          allUsers.where((u) => user.following.contains(u.id)).toList();

      setState(() {
        _user = user;
        _followers = followers;
        _following = following;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading followers/following: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      appBar: AppBarWidget(
        title: _user?.displayName ?? 'User',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colors.border,
                  width: 1,
                ),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorColor: colors.primary,
              labelColor: colors.primary,
              unselectedLabelColor: colors.textSecondary,
              labelStyle: theme.textTheme.labelLarge,
              tabs: [
                Tab(text: 'Followers (${_followers.length})'),
                Tab(text: 'Following (${_following.length})'),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: _isLoading
                ? ListScreenWrapper(
                    isLoading: true,
                    loadingMessage: 'Yükleniyor...',
                    child: const SizedBox.shrink(),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildUserList(_followers),
                      _buildUserList(_following),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList(List<UserModel> users) {
    if (users.isEmpty) {
      return EmptyState(
        icon: Icons.people_outline,
        title: 'No users yet',
        message: 'This list is empty',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      itemCount: users.length,
      // Add cache extent for better scrolling performance
      cacheExtent: 100,
      itemBuilder: (context, index) {
        final user = users[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: UserCard(
            user: user,
            showBio: true,
            showFollowStats: false,
            onTap: () {
              Navigator.pushNamed(
                context,
                '/profile',
                arguments: user.id,
              );
            },
            trailing: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}
