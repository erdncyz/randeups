import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import '../../tokens/app_typography.dart';
import '../../../models/user_model.dart';
import 'base_card.dart';

/// User card component for displaying user profile information
/// Used in discover screens, followers/following lists, and search results
class UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showBio;
  final bool showFollowStats;

  const UserCard({
    super.key,
    required this.user,
    this.onTap,
    this.trailing,
    this.showBio = true,
    this.showFollowStats = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return RepaintBoundary(
      child: BaseCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Picture with lazy loading
            user.photoURL != null && user.photoURL!.isNotEmpty
                ? CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: ClipOval(
                      child: user.photoURL!.startsWith('data:image')
                          ? Image.memory(
                              base64Decode(user.photoURL!.split(',').last),
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Text(
                                user.displayName.isNotEmpty
                                    ? user.displayName[0].toUpperCase()
                                    : '?',
                                style: AppTypography.headingMedium.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            )
                          : CachedNetworkImage(
                              imageUrl: user.photoURL!,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      theme.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Text(
                                user.displayName.isNotEmpty
                                    ? user.displayName[0].toUpperCase()
                                    : '?',
                                style: AppTypography.headingMedium.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                    ),
                  )
                : CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      user.displayName.isNotEmpty
                          ? user.displayName[0].toUpperCase()
                          : '?',
                      style: AppTypography.headingMedium.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
            const SizedBox(width: 10),

            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Display Name
                  Text(
                    user.displayName,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Follow Stats
                  if (showFollowStats)
                    Row(
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${user.followers.length} takipçi',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${user.following.length} takip',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Trailing Widget (e.g., follow button)
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
