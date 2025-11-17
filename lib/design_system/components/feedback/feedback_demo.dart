import 'package:flutter/material.dart';
import 'loading_indicator.dart';
import 'empty_state.dart';
import 'error_state.dart';
import 'skeleton_screens.dart';
import 'fade_in_content.dart';
import 'shimmer_card.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import '../../tokens/app_colors.dart';

/// Demo screen showcasing feedback components
class FeedbackDemo extends StatefulWidget {
  const FeedbackDemo({super.key});

  @override
  State<FeedbackDemo> createState() => _FeedbackDemoState();
}

class _FeedbackDemoState extends State<FeedbackDemo> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? DarkColors.background : LightColors.background,
      appBar: AppBar(
        title: Text(
          'Feedback Components',
          style: AppTypography.headingMedium.copyWith(
            color: isDark ? DarkColors.textPrimary : LightColors.textPrimary,
          ),
        ),
        backgroundColor: isDark ? DarkColors.surface : LightColors.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: isDark ? DarkColors.border : LightColors.border,
          ),
        ),
      ),
      body: Column(
        children: [
          // Segmented control
          Padding(
            padding: AppSpacing.paddingLG,
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? DarkColors.surface : LightColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? DarkColors.border : LightColors.border,
                ),
              ),
              child: Row(
                children: [
                  _buildSegment('Loading', 0, isDark),
                  _buildSegment('Empty', 1, isDark),
                  _buildSegment('Error', 2, isDark),
                ],
              ),
            ),
          ),
          
          // Content
          Expanded(
            child: _buildContent(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(String label, int index, bool isDark) {
    final isSelected = _selectedIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? DarkColors.primary : LightColors.primary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: AppTypography.labelLarge.copyWith(
              color: isSelected
                  ? Colors.white
                  : (isDark ? DarkColors.textSecondary : LightColors.textSecondary),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(bool isDark) {
    switch (_selectedIndex) {
      case 0:
        return _buildLoadingExamples(isDark);
      case 1:
        return _buildEmptyExamples(isDark);
      case 2:
        return _buildErrorExamples(isDark);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildLoadingExamples(bool isDark) {
    return ListView(
      padding: AppSpacing.paddingLG,
      children: [
        _buildSection(
          'Spinner Variant',
          const LoadingIndicator.spinner(),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Spinner with Message',
          const LoadingIndicator.spinner(
            message: 'Loading your data...',
          ),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Skeleton Variant',
          const LoadingIndicator.skeleton(),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Skeleton Loaders',
          Column(
            children: [
              SkeletonLoader(
                width: MediaQuery.of(context).size.width - 48,
                height: 80,
                borderRadius: 16,
              ),
              const SizedBox(height: AppSpacing.md),
              SkeletonLoader(
                width: MediaQuery.of(context).size.width - 48,
                height: 80,
                borderRadius: 16,
              ),
              const SizedBox(height: AppSpacing.md),
              SkeletonLoader(
                width: MediaQuery.of(context).size.width - 48,
                height: 80,
                borderRadius: 16,
              ),
            ],
          ),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Skeleton Screens',
          const Column(
            children: [
              UserCardSkeleton(),
              SizedBox(height: AppSpacing.md),
              AppointmentCardSkeleton(),
              SizedBox(height: AppSpacing.md),
              NotificationCardSkeleton(),
            ],
          ),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Shimmer Cards',
          const Column(
            children: [
              ShimmerUserCard(),
              SizedBox(height: AppSpacing.md),
              ShimmerAppointmentCard(),
              SizedBox(height: AppSpacing.md),
              ShimmerStatsCard(),
            ],
          ),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Fade-In Animation',
          _FadeInDemo(),
          isDark,
        ),
      ],
    );
  }

  Widget _buildEmptyExamples(bool isDark) {
    return ListView(
      padding: AppSpacing.paddingLG,
      children: [
        _buildSection(
          'Empty State with Action',
          EmptyState(
            icon: Icons.inbox_outlined,
            title: 'No messages yet',
            message: 'Start a conversation with your friends and colleagues',
            actionLabel: 'Start Chatting',
            onAction: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Action tapped!')),
              );
            },
          ),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Empty State without Action',
          const EmptyState(
            icon: Icons.search_off,
            title: 'No results found',
            message: 'Try adjusting your search criteria',
          ),
          isDark,
        ),
      ],
    );
  }

  Widget _buildErrorExamples(bool isDark) {
    return ListView(
      padding: AppSpacing.paddingLG,
      children: [
        _buildSection(
          'Error State with Retry',
          ErrorState(
            message: 'Unable to load data. Please check your connection.',
            onRetry: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Retrying...')),
              );
            },
          ),
          isDark,
        ),
        const SizedBox(height: AppSpacing.xxl),
        _buildSection(
          'Custom Error State',
          ErrorState(
            title: 'Connection Failed',
            message: 'We couldn\'t connect to the server. Please try again later.',
            icon: Icons.wifi_off,
            retryLabel: 'Reconnect',
            onRetry: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reconnecting...')),
              );
            },
          ),
          isDark,
        ),
      ],
    );
  }

  Widget _buildSection(String title, Widget child, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.headingSmall.copyWith(
            color: isDark ? DarkColors.textPrimary : LightColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          width: double.infinity,
          padding: AppSpacing.paddingXXL,
          decoration: BoxDecoration(
            color: isDark ? DarkColors.surface : LightColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? DarkColors.border : LightColors.border,
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}

/// Demo widget for fade-in animation
class _FadeInDemo extends StatefulWidget {
  @override
  State<_FadeInDemo> createState() => _FadeInDemoState();
}

class _FadeInDemoState extends State<_FadeInDemo> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  void _simulateLoading() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LoadingFadeIn(
          isLoading: _isLoading,
          loadingSkeleton: const ShimmerUserCard(),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  child: Icon(Icons.person),
                ),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'John Doe',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Software Engineer',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ElevatedButton(
          onPressed: _simulateLoading,
          child: const Text('Reload'),
        ),
      ],
    );
  }
}
