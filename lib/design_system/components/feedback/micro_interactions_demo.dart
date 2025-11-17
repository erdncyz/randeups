import 'package:flutter/material.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';
import '../buttons/primary_button.dart';
import '../buttons/secondary_button.dart';
import '../buttons/icon_button_widget.dart';
import '../cards/base_card.dart';
import '../cards/stats_card.dart';
import '../inputs/text_field_widget.dart';
import 'list_item_tap_feedback.dart';

/// Demo screen showcasing all micro-interactions in the design system
class MicroInteractionsDemo extends StatefulWidget {
  const MicroInteractionsDemo({super.key});

  @override
  State<MicroInteractionsDemo> createState() => _MicroInteractionsDemoState();
}

class _MicroInteractionsDemoState extends State<MicroInteractionsDemo> {
  final TextEditingController _textController = TextEditingController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Micro-Interactions Demo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section: Button Press Animations
            Text(
              'Button Press Animations',
              style: AppTypography.headingLarge.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Buttons scale down slightly when pressed, providing tactile feedback.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: 'Primary',
                    onPressed: () {},
                    icon: Icons.check,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SecondaryButton(
                    text: 'Secondary',
                    onPressed: () {},
                    icon: Icons.favorite_border,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButtonWidget(
                  icon: Icons.favorite,
                  onPressed: () {},
                  tooltip: 'Like',
                ),
                const SizedBox(width: AppSpacing.md),
                IconButtonWidget(
                  icon: Icons.share,
                  onPressed: () {},
                  tooltip: 'Share',
                ),
                const SizedBox(width: AppSpacing.md),
                IconButtonWidget(
                  icon: Icons.bookmark_border,
                  onPressed: () {},
                  tooltip: 'Bookmark',
                ),
              ],
            ),
            
            const SizedBox(height: AppSpacing.xxxl),
            
            // Section: Card Hover & Tap Effects
            Text(
              'Card Hover & Tap Effects',
              style: AppTypography.headingLarge.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Cards scale up on hover (desktop) and scale down on tap (mobile), with shadow changes.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            
            BaseCard(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Card tapped!')),
                );
              },
              child: Row(
                children: [
                  Icon(
                    Icons.touch_app,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Interactive Card',
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Tap or hover to see the effect',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            StatsCard(
              title: 'Total Appointments',
              value: '24',
              icon: Icons.event,
              subtitle: 'This month',
              trend: '+12%',
              isPositiveTrend: true,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Stats card tapped!')),
                );
              },
            ),
            
            const SizedBox(height: AppSpacing.xxxl),
            
            // Section: Input Focus Animations
            Text(
              'Input Focus Animations',
              style: AppTypography.headingLarge.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Input fields scale slightly and change border width when focused.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            
            TextFieldWidget(
              label: 'Email Address',
              hint: 'Enter your email',
              controller: _textController,
              prefixIcon: Icon(
                Icons.email_outlined,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            TextFieldWidget(
              label: 'Password',
              hint: 'Enter your password',
              obscureText: true,
              showPasswordToggle: true,
              prefixIcon: Icon(
                Icons.lock_outline,
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
            
            const SizedBox(height: AppSpacing.xxxl),
            
            // Section: List Item Tap Feedback
            Text(
              'List Item Tap Feedback',
              style: AppTypography.headingLarge.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'List items provide visual feedback with scale and background color changes.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            
            ...List.generate(5, (index) {
              final isSelected = _selectedIndex == index;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ListItemTapFeedback(
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3)
                          : theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.notifications_outlined,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'List Item ${index + 1}',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Tap to select this item',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: theme.colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            
            const SizedBox(height: AppSpacing.xxxl),
            
            // Summary
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Micro-Interactions Summary',
                        style: textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    '• Button press animations provide immediate tactile feedback\n'
                    '• Card hover effects enhance desktop experience\n'
                    '• Card tap feedback improves mobile interactions\n'
                    '• Input focus animations guide user attention\n'
                    '• List item feedback makes selections clear\n'
                    '• All animations use consistent timing and easing',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}
