import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();

  List<UserModel> _users = [];
  NotificationType? _selectedType;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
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

    _loadUsers();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _authService.getAllUsers();
      setState(() {
        _users = users;
      });
    } catch (e) {
      // Handle error silently
    }

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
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
      return '${difference.inDays}g önce';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}s önce';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}d önce';
    } else {
      return 'şimdi';
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.appointmentRequest:
        return Icons.calendar_today;
      case NotificationType.appointmentAccepted:
        return Icons.check_circle;
      case NotificationType.appointmentRejected:
        return Icons.cancel;
      case NotificationType.appointmentCancelled:
        return Icons.event_busy;
      case NotificationType.appointmentReminder:
        return Icons.alarm;
      case NotificationType.newFollower:
        return Icons.person_add;
      case NotificationType.newMessage:
        return Icons.message;
      case NotificationType.system:
        return Icons.info;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.appointmentRequest:
        return Colors.blue;
      case NotificationType.appointmentAccepted:
        return Colors.green;
      case NotificationType.appointmentRejected:
        return Colors.red;
      case NotificationType.appointmentCancelled:
        return Colors.orange;
      case NotificationType.appointmentReminder:
        return Colors.purple;
      case NotificationType.newFollower:
        return Colors.pink;
      case NotificationType.newMessage:
        return Colors.indigo;
      case NotificationType.system:
        return Colors.grey;
    }
  }

  void _handleNotificationTap(NotificationModel notification) async {
    // Mark as read
    await _notificationService.markAsRead(notification.id);

    // Navigate based on notification type
    switch (notification.type) {
      case NotificationType.appointmentRequest:
      case NotificationType.appointmentAccepted:
      case NotificationType.appointmentRejected:
      case NotificationType.appointmentCancelled:
        if (notification.appointmentId != null) {
          Navigator.pushNamed(context, '/appointments');
        }
        break;
      case NotificationType.newFollower:
        if (notification.senderId != null) {
          Navigator.pushNamed(
            context,
            '/profile',
            arguments: notification.senderId,
          );
        }
        break;
      case NotificationType.newMessage:
        if (notification.senderId != null) {
          final sender = _getUserById(notification.senderId!);
          Navigator.pushNamed(
            context,
            '/chat',
            arguments: {
              'userId': notification.senderId!,
              'userName': sender?.displayName ?? 'Bilinmeyen Kullanıcı',
            },
          );
        }
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back_ios_rounded,
                            color: isDark ? Colors.white : Colors.black,
                            size: 20,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Bildirimler',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const Spacer(),
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        onSelected: (value) async {
                          switch (value) {
                            case 'mark_all_read':
                              await _notificationService.markAllAsRead();
                              break;
                            case 'delete_all':
                              await _showDeleteAllDialog();
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'mark_all_read',
                            child: Row(
                              children: [
                                Icon(Icons.mark_email_read, size: 20),
                                const SizedBox(width: 8),
                                Text('Tümünü Okundu İşaretle'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete_all',
                            child: Row(
                              children: [
                                Icon(Icons.delete_sweep,
                                    size: 20, color: Colors.red),
                                const SizedBox(width: 8),
                                Text('Tümünü Sil',
                                    style: TextStyle(color: Colors.red)),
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

            // Filter Buttons
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  height: 50,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildFilterButton('Tümü', null, isDark),
                      const SizedBox(width: 8),
                      _buildFilterButton('Randevular',
                          NotificationType.appointmentRequest, isDark),
                      const SizedBox(width: 8),
                      _buildFilterButton(
                          'Takipçiler', NotificationType.newFollower, isDark),
                      const SizedBox(width: 8),
                      _buildFilterButton(
                          'Mesajlar', NotificationType.newMessage, isDark),
                      const SizedBox(width: 8),
                      _buildFilterButton(
                          'Sistem', NotificationType.system, isDark),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Notifications List
            Expanded(
              child: StreamBuilder<List<NotificationModel>>(
                stream: _notificationService.getUserNotifications(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Bildirimler yüklenemedi',
                        style: GoogleFonts.poppins(
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          const Color(0xFF667eea),
                        ),
                      ),
                    );
                  }

                  final notifications = snapshot.data!;
                  final filteredNotifications = _selectedType != null
                      ? notifications.where((n) {
                          // Randevular filtresi için tüm randevu tiplerini göster
                          if (_selectedType ==
                              NotificationType.appointmentRequest) {
                            return n.type ==
                                    NotificationType.appointmentRequest ||
                                n.type ==
                                    NotificationType.appointmentAccepted ||
                                n.type ==
                                    NotificationType.appointmentRejected ||
                                n.type ==
                                    NotificationType.appointmentCancelled ||
                                n.type == NotificationType.appointmentReminder;
                          }
                          return n.type == _selectedType;
                        }).toList()
                      : notifications;

                  return filteredNotifications.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.notifications_none,
                                size: 64,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Henüz bildiriminiz yok',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  color:
                                      isDark ? Colors.white70 : Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Yeni aktiviteler burada görünecek',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color:
                                      isDark ? Colors.white60 : Colors.black45,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filteredNotifications.length,
                          itemBuilder: (context, index) {
                            final notification = filteredNotifications[index];
                            final sender = notification.senderId != null
                                ? _getUserById(notification.senderId!)
                                : null;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () =>
                                      _handleNotificationTap(notification),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: notification.isRead
                                          ? (isDark
                                              ? Colors.white.withOpacity(0.05)
                                              : Colors.grey.withOpacity(0.05))
                                          : (isDark
                                              ? Colors.white.withOpacity(0.1)
                                              : Colors.white),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: notification.isRead
                                            ? (isDark
                                                ? Colors.white.withOpacity(0.1)
                                                : Colors.grey.withOpacity(0.2))
                                            : _getNotificationColor(
                                                    notification.type)
                                                .withOpacity(0.5),
                                        width: notification.isRead ? 1 : 2,
                                      ),
                                      boxShadow: notification.isRead
                                          ? null
                                          : [
                                              BoxShadow(
                                                color: _getNotificationColor(
                                                        notification.type)
                                                    .withOpacity(0.2),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                    ),
                                    child: Row(
                                      children: [
                                        // Notification Icon
                                        Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: _getNotificationColor(
                                                    notification.type)
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            _getNotificationIcon(
                                                notification.type),
                                            color: _getNotificationColor(
                                                notification.type),
                                            size: 24,
                                          ),
                                        ),

                                        const SizedBox(width: 16),

                                        // Notification Content
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      notification.title,
                                                      style:
                                                          GoogleFonts.poppins(
                                                        fontSize: 16,
                                                        fontWeight: notification
                                                                .isRead
                                                            ? FontWeight.w500
                                                            : FontWeight.w700,
                                                        color: isDark
                                                            ? Colors.white
                                                            : Colors.black,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    _formatTimestamp(
                                                        notification.timestamp),
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      color: isDark
                                                          ? Colors.white60
                                                          : Colors.black45,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                notification.message,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 14,
                                                  color: isDark
                                                      ? Colors.white70
                                                      : Colors.black54,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Action Buttons
                                        Column(
                                          children: [
                                            if (!notification.isRead)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color: _getNotificationColor(
                                                      notification.type),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            const SizedBox(height: 8),
                                            PopupMenuButton<String>(
                                              icon: Icon(
                                                Icons.more_vert,
                                                size: 16,
                                                color: isDark
                                                    ? Colors.white60
                                                    : Colors.black45,
                                              ),
                                              onSelected: (value) async {
                                                switch (value) {
                                                  case 'mark_read':
                                                    await _notificationService
                                                        .markAsRead(
                                                            notification.id);
                                                    break;
                                                  case 'delete':
                                                    await _notificationService
                                                        .deleteNotification(
                                                            notification.id);
                                                    break;
                                                }
                                              },
                                              itemBuilder: (context) => [
                                                if (!notification.isRead)
                                                  PopupMenuItem(
                                                    value: 'mark_read',
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                            Icons
                                                                .mark_email_read,
                                                            size: 16),
                                                        const SizedBox(
                                                            width: 8),
                                                        Text('Okundu İşaretle'),
                                                      ],
                                                    ),
                                                  ),
                                                PopupMenuItem(
                                                  value: 'delete',
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.delete,
                                                          size: 16,
                                                          color: Colors.red),
                                                      const SizedBox(width: 8),
                                                      Text('Sil',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.red)),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(String text, NotificationType? type, bool isDark) {
    final isSelected = _selectedType == type;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [const Color(0xFF667eea), const Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: isDark
                    ? [
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.05)
                      ]
                    : [
                        Colors.grey.withOpacity(0.1),
                        Colors.grey.withOpacity(0.05)
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? Colors.transparent
              : (isDark
                  ? Colors.white.withOpacity(0.15)
                  : Colors.grey.withOpacity(0.2)),
          width: 1.5,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFF667eea).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedType = type;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white : Colors.black),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDeleteAllDialog() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Tüm Bildirimleri Sil'),
        content:
            Text('Tüm bildirimlerinizi silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              await _notificationService.deleteAllNotifications();
              Navigator.pop(context);
            },
            child: Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
