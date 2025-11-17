import 'package:flutter/material.dart';
import '../../tokens/app_spacing.dart';
import 'loading_indicator.dart';

/// Skeleton screen for user card loading
class UserCardSkeleton extends StatelessWidget {
  const UserCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          // Avatar skeleton
          SkeletonLoader(
            width: 56,
            height: 56,
            borderRadius: 28,
          ),
          const SizedBox(width: AppSpacing.lg),
          // Text content skeleton
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(
                  width: double.infinity,
                  height: 16,
                  borderRadius: 8,
                ),
                const SizedBox(height: AppSpacing.sm),
                SkeletonLoader(
                  width: 120,
                  height: 14,
                  borderRadius: 7,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton screen for appointment card loading
class AppointmentCardSkeleton extends StatelessWidget {
  const AppointmentCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonLoader(
                width: 48,
                height: 48,
                borderRadius: 24,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLoader(
                      width: double.infinity,
                      height: 18,
                      borderRadius: 9,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SkeletonLoader(
                      width: 150,
                      height: 14,
                      borderRadius: 7,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SkeletonLoader(
            width: double.infinity,
            height: 14,
            borderRadius: 7,
          ),
          const SizedBox(height: AppSpacing.sm),
          SkeletonLoader(
            width: 200,
            height: 14,
            borderRadius: 7,
          ),
        ],
      ),
    );
  }
}

/// Skeleton screen for notification card loading
class NotificationCardSkeleton extends StatelessWidget {
  const NotificationCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(
            width: 40,
            height: 40,
            borderRadius: 20,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(
                  width: double.infinity,
                  height: 16,
                  borderRadius: 8,
                ),
                const SizedBox(height: AppSpacing.sm),
                SkeletonLoader(
                  width: double.infinity,
                  height: 14,
                  borderRadius: 7,
                ),
                const SizedBox(height: AppSpacing.xs),
                SkeletonLoader(
                  width: 100,
                  height: 12,
                  borderRadius: 6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton screen for stats card loading
class StatsCardSkeleton extends StatelessWidget {
  const StatsCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(
            width: 80,
            height: 14,
            borderRadius: 7,
          ),
          const SizedBox(height: AppSpacing.md),
          SkeletonLoader(
            width: 120,
            height: 32,
            borderRadius: 16,
          ),
          const SizedBox(height: AppSpacing.sm),
          SkeletonLoader(
            width: 100,
            height: 12,
            borderRadius: 6,
          ),
        ],
      ),
    );
  }
}

/// Skeleton screen for message preview loading
class MessagePreviewSkeleton extends StatelessWidget {
  const MessagePreviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          SkeletonLoader(
            width: 48,
            height: 48,
            borderRadius: 24,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SkeletonLoader(
                      width: 120,
                      height: 16,
                      borderRadius: 8,
                    ),
                    SkeletonLoader(
                      width: 60,
                      height: 12,
                      borderRadius: 6,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SkeletonLoader(
                  width: double.infinity,
                  height: 14,
                  borderRadius: 7,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton screen for list items
class ListItemSkeleton extends StatelessWidget {
  final int itemCount;

  const ListItemSkeleton({
    super.key,
    this.itemCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      itemCount: itemCount,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) => const UserCardSkeleton(),
    );
  }
}

/// Skeleton screen for profile header
class ProfileHeaderSkeleton extends StatelessWidget {
  const ProfileHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        children: [
          SkeletonLoader(
            width: 100,
            height: 100,
            borderRadius: 50,
          ),
          const SizedBox(height: AppSpacing.lg),
          SkeletonLoader(
            width: 150,
            height: 24,
            borderRadius: 12,
          ),
          const SizedBox(height: AppSpacing.sm),
          SkeletonLoader(
            width: 200,
            height: 16,
            borderRadius: 8,
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatSkeleton(),
              _buildStatSkeleton(),
              _buildStatSkeleton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatSkeleton() {
    return Column(
      children: [
        SkeletonLoader(
          width: 60,
          height: 24,
          borderRadius: 12,
        ),
        const SizedBox(height: AppSpacing.xs),
        SkeletonLoader(
          width: 80,
          height: 14,
          borderRadius: 7,
        ),
      ],
    );
  }
}
