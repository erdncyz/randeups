import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import '../models/message_model.dart';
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
import '../design_system/components/feedback/empty_state.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  final String userName;
  const ChatScreen({super.key, required this.userId, required this.userName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  final MessageService _messageService = MessageService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  UserModel? _otherUser;
  bool _isLoading = true;
  bool _isSending = false;
  bool _hasMarkedAsRead = false;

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
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      // Load other user data
      final otherUser = await _authService.getUserProfile(widget.userId);

      // Mark messages as read
      await _messageService.markMessagesAsRead(widget.userId);

      setState(() {
        _otherUser = otherUser;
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

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    // Mesaj gönderme izni kontrolü
    final canMessage = await _authService.canSendMessage(widget.userId);
    if (!canMessage) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bu kullanıcıya mesaj gönderemezsiniz'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      await _messageService.sendMessage(
        receiverId: widget.userId,
        content: _messageController.text.trim(),
      );

      _messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mesaj gönderilemedi: ${e.toString()}'),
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
          _isSending = false;
        });
      }
    }
  }

  Future<void> _showClearChatDialog() async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(
              Icons.delete_sweep,
              color: colors.error,
              size: 28,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Sohbeti Temizle',
                style: AppTypography.headingLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Bu sohbetteki tüm mesajları silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.',
          style: AppTypography.bodyMedium.copyWith(
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'İptal',
              style: AppTypography.labelLarge.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              // Close confirmation dialog first
              Navigator.of(context).pop();

              // Wait a bit for dialog to close
              await Future.delayed(const Duration(milliseconds: 100));

              if (!mounted) return;

              // Show loading indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => WillPopScope(
                  onWillPop: () async => false,
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colors.primary,
                      ),
                    ),
                  ),
                ),
              );

              try {
                print('🗑️ Sohbet temizleme başlatılıyor...');
                await _messageService.clearConversation(widget.userId);
                print('✅ Sohbet temizleme tamamlandı');

                // Wait a bit for stream to update
                await Future.delayed(const Duration(milliseconds: 300));

                if (!mounted) return;

                // Close loading dialog - use try-catch in case context is invalid
                try {
                  Navigator.of(context, rootNavigator: true).pop();
                } catch (e) {
                  print('Dialog kapatma hatası (normal): $e');
                }

                // Show success message
                if (mounted) {
                  try {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Sohbet başarıyla temizlendi'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  } catch (e) {
                    print('SnackBar gösterme hatası: $e');
                  }
                }
              } catch (e) {
                print('❌ Sohbet temizleme hatası: $e');

                if (!mounted) return;

                // Close loading dialog
                try {
                  Navigator.of(context, rootNavigator: true).pop();
                } catch (e) {
                  print('Dialog kapatma hatası: $e');
                }

                // Show error message
                if (mounted) {
                  try {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Sohbet temizlenemedi: ${e.toString()}'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  } catch (e) {
                    print('SnackBar gösterme hatası: $e');
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Temizle',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate =
        DateTime(timestamp.year, timestamp.month, timestamp.day);

    if (messageDate == today) {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Dün ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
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
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: colors.border,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButtonWidget(
                        icon: Icons.arrow_back_ios_rounded,
                        onPressed: () => Navigator.pop(context),
                        size: 44,
                      ),

                      const SizedBox(width: AppSpacing.md),

                      // User Avatar
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [colors.primary, colors.secondary],
                          ),
                        ),
                        child: ClipOval(
                          child: _otherUser?.photoURL != null &&
                                  _otherUser!.photoURL!.isNotEmpty
                              ? (_otherUser!.photoURL!.startsWith('data:image')
                                  ? Image.memory(
                                      base64Decode(
                                          _otherUser!.photoURL!.split(',').last),
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                        Icons.person,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: _otherUser!.photoURL!,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const Icon(
                                        Icons.person,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                      errorWidget: (context, url, error) =>
                                          const Icon(
                                        Icons.person,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    ))
                              : const Icon(
                                  Icons.person,
                                  size: 20,
                                  color: Colors.white,
                                ),
                        ),
                      ),

                      const SizedBox(width: AppSpacing.md),

                      // User Info
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/profile',
                              arguments: widget.userId,
                            );
                          },
                          child: Text(
                            widget.userName,
                            style: AppTypography.headingSmall.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ),

                      // More options
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert,
                          color: colors.textPrimary,
                        ),
                        color: colors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onSelected: (value) {
                          switch (value) {
                            case 'profile':
                              Navigator.pushNamed(
                                context,
                                '/profile',
                                arguments: widget.userId,
                              );
                              break;
                            case 'clear':
                              _showClearChatDialog();
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'profile',
                            child: Row(
                              children: [
                                Icon(Icons.person, size: 20, color: colors.textPrimary),
                                const SizedBox(width: AppSpacing.md),
                                Text(
                                  'Profili Görüntüle',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'clear',
                            child: Row(
                              children: [
                                Icon(Icons.delete_sweep,
                                    size: 20, color: colors.error),
                                const SizedBox(width: AppSpacing.md),
                                Text(
                                  'Sohbeti Temizle',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: colors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Messages List
            Expanded(
              child: StreamBuilder<List<MessageModel>>(
                stream: _messageService.getConversation(widget.userId),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Mesajlar yüklenemedi',
                        style: AppTypography.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                      ),
                    );
                  }

                  // Reverse the list from the service (which is Oldest->Newest)
                  // so that we have Newest->Oldest.
                  // Combined with ListView(reverse: true), Newest will be at Bottom (Index 0).
                  final messages = snapshot.data!.reversed.toList();

                  // Mark messages as read when there are unread messages
                  if (messages.isNotEmpty) {
                    // Check if there are unread messages from the other user
                    final hasUnreadMessages = messages.any(
                        (msg) => msg.senderId == widget.userId && !msg.isRead);

                    if (hasUnreadMessages && !_hasMarkedAsRead) {
                      _hasMarkedAsRead = true;
                      // Mark as read immediately
                      _messageService.markMessagesAsRead(widget.userId);
                    } else if (!hasUnreadMessages && _hasMarkedAsRead) {
                      // Reset flag when all messages are read
                      _hasMarkedAsRead = false;
                    }
                  }

                  // No need to manually scroll to bottom with reverse:true, 
                  // as offset 0 is the bottom.

                  return messages.isEmpty
                      ? const EmptyState(
                          icon: Icons.message_outlined,
                          title: 'Henüz mesaj yok',
                          message: 'Mesajlaşmaya başlayın',
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: AppSpacing.paddingXL,
                          itemCount: messages.length,
                          // Add cache extent for better scrolling performance
                          cacheExtent: 100,
                          // Reverse the list for chat messages
                          reverse: true,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            final isMe = message.senderId ==
                                _authService.currentUser?.uid;

                            return Container(
                              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                              child: Row(
                                mainAxisAlignment: isMe
                                    ? MainAxisAlignment.end
                                    : MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (!isMe) ...[
                                    // Other user's avatar
                                    Container(
                                      width: 32,
                                      height: 32,
                                      margin: const EdgeInsets.only(right: AppSpacing.sm),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [colors.primary, colors.secondary],
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: _otherUser?.photoURL != null &&
                                                _otherUser!.photoURL!.isNotEmpty
                                            ? (_otherUser!.photoURL!
                                                    .startsWith('data:image')
                                                ? Image.memory(
                                                    base64Decode(_otherUser!
                                                        .photoURL!
                                                        .split(',')
                                                        .last),
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (context,
                                                            error,
                                                            stackTrace) =>
                                                        const Icon(
                                                      Icons.person,
                                                      size: 16,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                : CachedNetworkImage(
                                                    imageUrl:
                                                        _otherUser!.photoURL!,
                                                    fit: BoxFit.cover,
                                                    placeholder:
                                                        (context, url) =>
                                                            const Icon(
                                                      Icons.person,
                                                      size: 16,
                                                      color: Colors.white,
                                                    ),
                                                    errorWidget: (context, url,
                                                            error) =>
                                                        const Icon(
                                                      Icons.person,
                                                      size: 16,
                                                      color: Colors.white,
                                                    ),
                                                  ))
                                            : const Icon(
                                                Icons.person,
                                                size: 16,
                                                color: Colors.white,
                                              ),
                                      ),
                                    ),
                                  ],

                                  // Message bubble
                                  Flexible(
                                    child: Container(
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            MediaQuery.of(context).size.width *
                                                0.75,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                                      decoration: BoxDecoration(
                                        color: isMe
                                            ? colors.primary
                                            : colors.surfaceVariant,
                                        borderRadius:
                                            BorderRadius.circular(20).copyWith(
                                          bottomLeft: isMe
                                              ? const Radius.circular(20)
                                              : const Radius.circular(4),
                                          bottomRight: isMe
                                              ? const Radius.circular(4)
                                              : const Radius.circular(20),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            message.content,
                                            style: AppTypography.bodyMedium.copyWith(
                                              color: isMe
                                                  ? Colors.white
                                                  : colors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                _formatTimestamp(
                                                    message.timestamp),
                                                style: AppTypography.labelSmall.copyWith(
                                                  color: isMe
                                                      ? Colors.white
                                                          .withOpacity(0.7)
                                                      : colors.textTertiary,
                                                ),
                                              ),
                                              if (isMe) ...[
                                                const SizedBox(width: AppSpacing.xs),
                                                Icon(
                                                  message.isRead
                                                      ? Icons.done_all
                                                      : Icons.done,
                                                  size: 12,
                                                  color: message.isRead
                                                      ? colors.info
                                                      : Colors.white
                                                          .withOpacity(0.7),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                },
              ),
            ),

            // Message Input
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: AppSpacing.paddingXL,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      top: BorderSide(
                        color: colors.border,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [


                      // Message input field
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceVariant,
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: colors.border,
                            ),
                          ),
                          child: TextField(
                            controller: _messageController,
                            style: AppTypography.bodyLarge.copyWith(
                              color: colors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Mesajınızı yazın...',
                              hintStyle: AppTypography.bodyLarge.copyWith(
                                color: colors.textSecondary,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xl,
                                vertical: AppSpacing.md,
                              ),
                            ),
                            maxLines: null,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (_) =>
                                setState(() {}), // Butonu güncellemek için
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                      ),

                      const SizedBox(width: AppSpacing.md),

                      // Send button
                      Container(
                        decoration: BoxDecoration(
                          color: _messageController.text.trim().isNotEmpty
                              ? colors.primary
                              : colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: IconButton(
                          onPressed:
                              _messageController.text.trim().isNotEmpty &&
                                      !_isSending
                                  ? _sendMessage
                                  : null,
                          icon: _isSending
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.send,
                                  color:
                                      _messageController.text.trim().isNotEmpty
                                          ? Colors.white
                                          : colors.textSecondary,
                                  size: 20,
                                ),
                        ),
                      ),
                    ],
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
