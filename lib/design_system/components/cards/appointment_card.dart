import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../tokens/app_spacing.dart';
import '../../../models/appointment_model.dart';
import 'base_card.dart';

/// Appointment card component for displaying appointment information
/// Used in appointments list, calendar view, and dashboard
class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback? onTap;
  final Widget? actions;
  final bool showStatus;
  final bool compact;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.actions,
    this.showStatus = true,
    this.compact = false,
  });

  Color _getStatusColor(BuildContext context, AppointmentStatus status) {
    final theme = Theme.of(context);
    switch (status) {
      case AppointmentStatus.accepted:
        return theme.colorScheme.tertiary;
      case AppointmentStatus.pending:
        return theme.colorScheme.secondary;
      case AppointmentStatus.rejected:
      case AppointmentStatus.cancelled:
        return theme.colorScheme.error;
      case AppointmentStatus.completed:
        return theme.colorScheme.primary;
      case AppointmentStatus.followRequestRequired:
        return theme.colorScheme.secondary;
    }
  }

  String _getStatusText(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.accepted:
        return 'Kabul Edildi';
      case AppointmentStatus.pending:
        return 'Bekliyor';
      case AppointmentStatus.rejected:
        return 'Reddedildi';
      case AppointmentStatus.cancelled:
        return 'İptal Edildi';
      case AppointmentStatus.completed:
        return 'Tamamlandı';
      case AppointmentStatus.followRequestRequired:
        return 'Takip Gerekli';
    }
  }

  IconData _getStatusIcon(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.accepted:
        return Icons.check_circle_outline;
      case AppointmentStatus.pending:
        return Icons.schedule;
      case AppointmentStatus.rejected:
        return Icons.cancel_outlined;
      case AppointmentStatus.cancelled:
        return Icons.block;
      case AppointmentStatus.completed:
        return Icons.check_circle;
      case AppointmentStatus.followRequestRequired:
        return Icons.person_add_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final statusColor = _getStatusColor(context, appointment.status);

    return RepaintBoundary(
      child: BaseCard(
        onTap: onTap,
        padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title and status
            Row(
              children: [
                Expanded(
                  child: Text(
                    appointment.title,
                    style: compact
                        ? textTheme.headlineSmall
                        : textTheme.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showStatus) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(appointment.status),
                          size: 16,
                          color: statusColor,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          _getStatusText(appointment.status),
                          style: textTheme.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),

            if (!compact) ...[
              const SizedBox(height: AppSpacing.md),

              // Description
              if (appointment.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(
                    appointment.description,
                    style: textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],

            const SizedBox(height: AppSpacing.sm),

            // Date and Time
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  DateFormat('dd MMMM yyyy', 'tr_TR')
                      .format(appointment.dateTime),
                  style: textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  DateFormat('HH:mm').format(appointment.dateTime),
                  style: textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            // Location
            if (appointment.location.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      appointment.location,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            // Reminder indicator
            if (appointment.isReminderSet) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 16,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Hatırlatıcı ayarlandı',
                    style: textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ],

            // Actions
            if (actions != null) ...[
              const SizedBox(height: AppSpacing.md),
              actions!,
            ],
          ],
        ),
      ),
    );
  }
}
