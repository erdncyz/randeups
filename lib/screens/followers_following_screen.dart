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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    return StreamBuilder<UserModel?>(
      stream: _authService.streamUser(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBarWidget(
              title: 'Loading...',
              showBackButton: true,
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBarWidget(
              title: 'User',
              showBackButton: true,
            ),
            body: const Center(child: Text('User not found')),
          );
        }

        final user = snapshot.data!;

        return Scaffold(
          appBar: AppBarWidget(
            title: user.displayName,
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
                    Tab(text: 'Takipçiler (${user.followers.length})'),
                    Tab(text: 'Takip (${user.following.length})'),
                  ],
                ),
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildFollowersList(user.followers),
                    _buildFollowingList(user.following),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFollowersList(List<String> followerIds) {
    if (followerIds.isEmpty) {
      return const EmptyState(
        icon: Icons.people_outline,
        title: 'Henüz takipçi yok',
        message: 'Bu kullanıcının henüz takipçisi bulunmuyor',
      );
    }

    return FutureBuilder<List<UserModel>>(
      future: _loadUsers(followerIds),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyState(
            icon: Icons.people_outline,
            title: 'Takipçi bulunamadı',
            message: 'Takipçiler yüklenemedi',
          );
        }

        return _buildUserList(snapshot.data!);
      },
    );
  }

  Widget _buildFollowingList(List<String> followingIds) {
    if (followingIds.isEmpty) {
      return const EmptyState(
        icon: Icons.people_outline,
        title: 'Henüz kimse takip edilmiyor',
        message: 'Bu kullanıcı henüz kimseyi takip etmiyor',
      );
    }

    return FutureBuilder<List<UserModel>>(
      future: _loadUsers(followingIds),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyState(
            icon: Icons.people_outline,
            title: 'Kullanıcı bulunamadı',
            message: 'Takip edilen kullanıcılar yüklenemedi',
          );
        }

        return _buildUserList(snapshot.data!);
      },
    );
  }

  Future<List<UserModel>> _loadUsers(List<String> userIds) async {
    final users = <UserModel>[];
    for (final userId in userIds) {
      try {
        final user = await _authService.getUserProfile(userId);
        users.add(user);
      } catch (e) {
        print('Error loading user $userId: $e');
      }
    }
    return users;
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
