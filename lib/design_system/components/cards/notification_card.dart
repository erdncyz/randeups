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
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
    this.onDismiss,
    this.compact = false,
    this.onAccept,
    this.onReject,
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
            // Icon with gradient
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    typeColor.withValues(alpha: 0.2),
                    typeColor.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: typeColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                _getTypeIcon(notification.type),
                color: typeColor,
                size: 22,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: notification.isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: notification.isRead
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurface,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _getRelativeTime(notification.timestamp),
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Message
                  Text(
                    notification.message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: notification.isRead
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.onSurface.withValues(alpha: 0.8),
                      height: 1.4,
                    ),
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Follow request action buttons
                  if (notification.type == NotificationType.followRequest &&
                      onAccept != null &&
                      onReject != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: ElevatedButton(
                              onPressed: onAccept,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Kabul Et',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: OutlinedButton(
                              onPressed: onReject,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                                backgroundColor: Colors.transparent,
                                side: BorderSide(
                                    color: theme.colorScheme.error, width: 1.5),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Reddet',
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
