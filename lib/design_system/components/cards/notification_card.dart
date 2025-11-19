import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../tokens/app_spacing.dart';
import '../../../models/notification_model.dart';
import 'base_card.dart';

/// Notification card component for displaying notifications
/// Used in notifications screen and notification center
class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final bool compact;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
    this.onDismiss,
    this.compact = false,
  });

  Color _getTypeColor(BuildContext context, NotificationType type) {
    final theme = Theme.of(context);
    switch (type) {
      case NotificationType.appointmentRequest:
      case NotificationType.appointmentAccepted:
        return theme.colorScheme.primary;
      case NotificationType.appointmentRejected:
      case NotificationType.appointmentCancelled:
        return theme.colorScheme.error;
      case NotificationType.appointmentReminder:
        return theme.colorScheme.secondary;
      case NotificationType.newFollower:
      case NotificationType.followRequest:
      case NotificationType.followAccepted:
        return theme.colorScheme.tertiary;
      case NotificationType.newMessage:
        return theme.colorScheme.primary;
      case NotificationType.system:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.appointmentRequest:
        return Icons.event_outlined;
      case NotificationType.appointmentAccepted:
        return Icons.check_circle_outline;
      case NotificationType.appointmentRejected:
        return Icons.cancel_outlined;
      case NotificationType.appointmentCancelled:
        return Icons.event_busy_outlined;
      case NotificationType.appointmentReminder:
        return Icons.notifications_active_outlined;
      case NotificationType.newFollower:
      case NotificationType.followRequest:
        return Icons.person_add_outlined;
      case NotificationType.followAccepted:
        return Icons.check_circle_outline;
      case NotificationType.newMessage:
        return Icons.message_outlined;
      case NotificationType.system:
        return Icons.info_outline;
    }
  }

  String _getRelativeTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(timestamp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final typeColor = _getTypeColor(context, notification.type);

    return RepaintBoundary(
      child: BaseCard(
        onTap: onTap,
        padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
        backgroundColor: notification.isRead 
            ? null 
            : theme.colorScheme.primaryContainer.withValues(alpha: 0.05),
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getTypeIcon(notification.type),
              color: typeColor,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and timestamp
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: (compact 
                            ? textTheme.bodyLarge 
                            : textTheme.headlineSmall)?.copyWith(
                          fontWeight: notification.isRead 
                              ? FontWeight.w500 
                              : FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      _getRelativeTime(notification.timestamp),
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                
                // Message
                Text(
                  notification.message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: notification.isRead 
                        ? theme.colorScheme.onSurfaceVariant 
                        : theme.colorScheme.onSurface,
                  ),
                  maxLines: compact ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                ),
                
                // Unread indicator
                if (!notification.isRead && !compact) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Dismiss button
          if (onDismiss != null) ...[
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: onDismiss,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
      ),
    );
  }
}
