import 'package:flutter/material.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import 'base_card.dart';

/// Stats card component for displaying statistics and metrics
/// Used in dashboard and analytics screens
class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? iconColor;
  final String? subtitle;
  final String? trend;
  final bool isPositiveTrend;
  final VoidCallback? onTap;
  final bool compact;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.iconColor,
    this.subtitle,
    this.trend,
    this.isPositiveTrend = true,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final effectiveIconColor = iconColor ?? theme.colorScheme.primary;

    return RepaintBoundary(
      child: BaseCard(
        onTap: onTap,
        padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon and title row
          Row(
            children: [
              Container(
                width: compact ? 40 : 48,
                height: compact ? 40 : 48,
                decoration: BoxDecoration(
                  color: effectiveIconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: effectiveIconColor,
                  size: compact ? 20 : 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: compact 
                      ? textTheme.bodyMedium 
                      : textTheme.headlineSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          
          SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
          
          // Value
          Text(
            value,
            style: compact 
                ? AppTypography.displaySmall.copyWith(
                    color: theme.colorScheme.onSurface,
                  )
                : AppTypography.displayLarge.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
          ),
          
          // Subtitle and trend
          if (subtitle != null || trend != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (subtitle != null)
                  Expanded(
                    child: Text(
                      subtitle!,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (trend != null) ...[
                  if (subtitle != null) const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: (isPositiveTrend 
                          ? theme.colorScheme.tertiary 
                          : theme.colorScheme.error).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositiveTrend 
                              ? Icons.trending_up 
                              : Icons.trending_down,
                          size: 14,
                          color: isPositiveTrend 
                              ? theme.colorScheme.tertiary 
                              : theme.colorScheme.error,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          trend!,
                          style: textTheme.labelSmall?.copyWith(
                            color: isPositiveTrend 
                                ? theme.colorScheme.tertiary 
                                : theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
      ),
    );
  }
}
