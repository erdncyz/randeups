import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/message_service.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_animations.dart';
import '../design_system/components/buttons/icon_button_widget.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/components/feedback/empty_state.dart';
import '../design_system/components/inputs/text_field_widget.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  final MessageService _messageService = MessageService();

  List<ConversationSummary> _conversations = [];
  List<UserModel> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: AppAnimations.fadeIn,
      vsync: this,
    );

    _slideController = AnimationController(
      duration: AppAnimations.slideIn,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: AppAnimations.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: AppAnimations.easeOut,
    ));

    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final conversations = await _messageService.getConversations();
      final users = await _authService.getAllUsers();

      print(
          'Loaded ${conversations.length} conversations and ${users.length} users');

      setState(() {
        _conversations = conversations;
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        _isLoading = false;
      });
    }

    _fadeController.forward();
    Future.delayed(AppAnimations.staggerDelay, () {
      _slideController.forward();
    });
  }

  UserModel? _getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}g';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}s';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}d';
    } else {
      return 'şimdi';
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: AppSpacing.paddingXL,
                  child: Row(
                    children: [
                      IconButtonWidget(
                        icon: Icons.arrow_back_ios_rounded,
                        onPressed: () => Navigator.pop(context),
                        size: 44,
                      ),
                      const Spacer(),
                      Text(
                        'Mesajlar',
                        style: AppTypography.headingLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
              ),
            ),

            // Conversations List
            Expanded(
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _conversations.isEmpty
                      ? EmptyState(
                          icon: Icons.message_outlined,
                          title: 'Henüz mesajınız yok',
                          message: 'Kullanıcılarla mesajlaşmaya başlayın',
                        )
                      : ListView.builder(
                          padding: AppSpacing.horizontalXL,
                          itemCount: _conversations.length,
                          // Add cache extent for better scrolling performance
                          cacheExtent: 100,
                          itemBuilder: (context, index) {
                            final conversation = _conversations[index];
                            final otherUser =
                                _getUserById(conversation.otherUserId);

                            return Container(
                              margin: const EdgeInsets.only(bottom: AppSpacing.md),
                              child: Dismissible(
                                key: Key(conversation.otherUserId),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: AppSpacing.lg),
                                  decoration: BoxDecoration(
                                    color: colors.error,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                confirmDismiss: (direction) async {
                                  return await showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        backgroundColor: colors.surface,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        title: Text(
                                          'Sohbeti Sil',
                                          style: AppTypography.headingMedium.copyWith(
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                        content: Text(
                                          '${otherUser?.displayName ?? "Bu kullanıcı"} ile olan tüm mesajları silmek istediğinizden emin misiniz?',
                                          style: AppTypography.bodyMedium.copyWith(
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(context).pop(false),
                                            child: Text(
                                              'İptal',
                                              style: TextStyle(color: colors.textSecondary),
                                            ),
                                          ),
                                          ElevatedButton(
                                            onPressed: () => Navigator.of(context).pop(true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: colors.error,
                                            ),
                                            child: const Text(
                                              'Sil',
                                              style: TextStyle(color: Colors.white),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                onDismissed: (direction) async {
                                  try {
                                    await _messageService.clearConversation(conversation.otherUserId);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Text('Sohbet silindi'),
                                          backgroundColor: Colors.green,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                    _loadData();
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Sohbet silinemedi: $e'),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                    _loadData();
                                  }
                                },
                                child: BaseCard(
                                  padding: AppSpacing.paddingLG,
                                  onTap: () async {
                                    await Navigator.pushNamed(
                                      context,
                                      '/chat',
                                      arguments: {
                                        'userId': conversation.otherUserId,
                                        'userName': otherUser?.displayName ??
                                            'Bilinmeyen Kullanıcı',
                                      },
                                    );
                                    // Refresh conversations when returning from chat
                                    _loadData();
                                  },
                                  child: Row(
                                  children: [
                                    // User Avatar
                                    Stack(
                                      children: [
                                        Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [
                                                colors.primary,
                                                colors.secondary,
                                              ],
                                            ),
                                          ),
                                          child: ClipOval(
                                          child: otherUser?.photoURL != null &&
                                                  otherUser!.photoURL!.isNotEmpty
                                              ? (otherUser.photoURL!
                                                      .startsWith('data:image')
                                                  ? Image.memory(
                                                      base64Decode(otherUser
                                                          .photoURL!
                                                          .split(',')
                                                          .last),
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (context,
                                                              error,
                                                              stackTrace) =>
                                                          const Icon(
                                                        Icons.person,
                                                        size: 30,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : CachedNetworkImage(
                                                      imageUrl:
                                                          otherUser.photoURL!,
                                                      fit: BoxFit.cover,
                                                      placeholder: (context,
                                                              url) =>
                                                          const Icon(
                                                        Icons.person,
                                                        size: 30,
                                                        color: Colors.white,
                                                      ),
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          const Icon(
                                                        Icons.person,
                                                        size: 30,
                                                        color: Colors.white,
                                                      ),
                                                    ))
                                              : const Icon(
                                                  Icons.person,
                                                  size: 30,
                                                  color: Colors.white,
                                                ),
                                          ),
                                        ),
                                        if (conversation.unreadCount > 0)
                                          Positioned(
                                            right: 0,
                                            top: 0,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.all(AppSpacing.xs),
                                              decoration: BoxDecoration(
                                                color: colors.error,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                conversation.unreadCount >
                                                        99
                                                    ? '99+'
                                                    : conversation
                                                        .unreadCount
                                                        .toString(),
                                                style: AppTypography.labelSmall.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),

                                    const SizedBox(width: AppSpacing.lg),

                                    // Message Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  otherUser?.displayName ??
                                                      'Bilinmeyen Kullanıcı',
                                                  style:
                                                      AppTypography.headingSmall.copyWith(
                                                    color: colors.textPrimary,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                _formatTimestamp(
                                                    conversation.lastMessage
                                                        .timestamp),
                                                style: AppTypography.bodySmall.copyWith(
                                                  color: colors.textTertiary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  conversation
                                                      .lastMessage.content,
                                                  style:
                                                      AppTypography.bodyMedium.copyWith(
                                                    color: conversation
                                                                .unreadCount >
                                                            0
                                                        ? colors.textPrimary
                                                        : colors.textSecondary,
                                                    fontWeight: conversation
                                                                .unreadCount >
                                                            0
                                                        ? FontWeight.w500
                                                        : FontWeight.normal,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              if (conversation.unreadCount >
                                                  0)
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  margin: const EdgeInsets.only(left: AppSpacing.sm),
                                                  decoration: BoxDecoration(
                                                    color: colors.primary,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewMessageDialog,
        backgroundColor: colors.primary,
        child: const Icon(
          Icons.edit,
          color: Colors.white,
        ),
      ),
    );
  }

  Future<void> _showNewMessageDialog() async {
    print('Opening new message dialog with ${_users.length} users');

    // If users not loaded yet, load them
    if (_users.isEmpty) {
      try {
        final users = await _authService.getAllUsers();
        setState(() {
          _users = users;
        });
      } catch (e) {
        print('Error loading users: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Kullanıcılar yüklenemedi: ${e.toString()}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
        return;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _NewMessageSheet(
        users: _users,
        currentUserId: _authService.currentUser?.uid ?? '',
      ),
    );
  }
}

class _NewMessageSheet extends StatefulWidget {
  final List<UserModel> users;
  final String currentUserId;

  const _NewMessageSheet({
    required this.users,
    required this.currentUserId,
  });

  @override
  State<_NewMessageSheet> createState() => _NewMessageSheetState();
}

class _NewMessageSheetState extends State<_NewMessageSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> get _filteredUsers {
    print(
        'Total users: ${widget.users.length}, Current user: ${widget.currentUserId}');

    // Filter out current user
    var allEligibleUsers = widget.users.where((user) {
      if (user.id == widget.currentUserId) return false;
      return true;
    }).toList();

    // If search query is present, search in ALL eligible users
    if (_searchQuery.isNotEmpty) {
      final searchResults = allEligibleUsers.where((user) {
        return user.displayName
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
      
      print('After search query "$_searchQuery": ${searchResults.length}');
      return searchResults;
    }

    // If no search query, show only followed users
    final followedUsers = allEligibleUsers.where((user) {
      // Bu kullanıcıyı takip ediyor muyuz?
      return user.followers.contains(widget.currentUserId);
    }).toList();

    print('After filtering following users: ${followedUsers.length}');
    return followedUsers;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.md),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: AppSpacing.paddingXL,
            child: Row(
              children: [
                Text(
                  'Yeni Mesaj',
                  style: AppTypography.headingLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButtonWidget(
                  icon: Icons.close,
                  onPressed: () => Navigator.pop(context),
                  size: 44,
                ),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: AppSpacing.horizontalXL,
            child: TextFieldWidget(
              controller: _searchController,
              hint: 'Kullanıcı ara...',
              prefixIcon: const Icon(Icons.search),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Users list
          Expanded(
            child: _filteredUsers.isEmpty
                ? EmptyState(
                    icon: Icons.people_outline,
                    title: _searchQuery.isEmpty
                        ? 'Henüz sohbet başlatmadınız'
                        : 'Kullanıcı bulunamadı',
                    message: _searchQuery.isEmpty
                        ? 'Yeni bir sohbet başlatmak için yukarıdan kullanıcı arayın'
                        : 'Farklı bir arama yapın',
                  )
                : ListView.builder(
                    padding: AppSpacing.horizontalXL,
                    itemCount: _filteredUsers.length,
                    // Add cache extent for better scrolling performance
                    cacheExtent: 100,
                    itemBuilder: (context, index) {
                      final user = _filteredUsers[index];
                      return BaseCard(
                        padding: AppSpacing.paddingMD,
                        onTap: () async {
                          // Navigate to chat
                          Navigator.pop(context);
                          await Navigator.pushNamed(
                            context,
                            '/chat',
                            arguments: {
                              'userId': user.id,
                              'userName': user.displayName,
                            },
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [colors.primary, colors.secondary],
                                ),
                              ),
                              child: ClipOval(
                              child: user.photoURL != null &&
                                      user.photoURL!.isNotEmpty
                                  ? (user.photoURL!.startsWith('data:image')
                                      ? Image.memory(
                                          base64Decode(
                                              user.photoURL!.split(',').last),
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                          ),
                                        )
                                      : CachedNetworkImage(
                                          imageUrl: user.photoURL!,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                          ),
                                          errorWidget: (context, url, error) =>
                                              const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                          ),
                                        ))
                                  : const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.displayName,
                                    style: AppTypography.headingSmall.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  if (user.bio != null && user.bio!.isNotEmpty)
                                    Text(
                                      user.bio!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
