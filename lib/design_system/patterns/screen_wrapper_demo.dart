import 'package:flutter/material.dart';
import 'screen_wrapper.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Demo screen showcasing the ScreenWrapper pattern
class ScreenWrapperDemo extends StatefulWidget {
  const ScreenWrapperDemo({super.key});

  @override
  State<ScreenWrapperDemo> createState() => _ScreenWrapperDemoState();
}

class _ScreenWrapperDemoState extends State<ScreenWrapperDemo> {
  bool _isLoading = false;
  bool _hasError = false;
  int _refreshCount = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen Wrapper Demo'),
      ),
      body: Column(
        children: [
          // Control buttons
          Padding(
            padding: AppSpacing.paddingLG,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = !_isLoading;
                      _hasError = false;
                    });
                  },
                  child: Text(_isLoading ? 'Hide Loading' : 'Show Loading'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _hasError = !_hasError;
                      _isLoading = false;
                    });
                  },
                  child: Text(_hasError ? 'Hide Error' : 'Show Error'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = false;
                      _hasError = false;
                    });
                  },
                  child: const Text('Show Content'),
                ),
              ],
            ),
          ),
          const Divider(),
          
          // Screen wrapper demo
          Expanded(
            child: ScreenWrapper(
              isLoading: _isLoading,
              loadingMessage: 'Loading content...',
              hasError: _hasError,
              errorMessage: 'Failed to load content. Please try again.',
              errorTitle: 'Oops!',
              onRetry: () {
                setState(() {
                  _hasError = false;
                  _isLoading = true;
                });
                
                // Simulate loading
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) {
                    setState(() {
                      _isLoading = false;
                    });
                  }
                });
              },
              onRefresh: () async {
                await Future.delayed(const Duration(seconds: 1));
                setState(() {
                  _refreshCount++;
                });
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Screen Wrapper Demo',
                    style: AppTypography.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'This screen demonstrates the ScreenWrapper pattern with:',
                    style: AppTypography.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildFeatureItem('✓ Safe area handling'),
                  _buildFeatureItem('✓ Background gradient'),
                  _buildFeatureItem('✓ Scroll behavior'),
                  _buildFeatureItem('✓ Loading state support'),
                  _buildFeatureItem('✓ Error state support'),
                  _buildFeatureItem('✓ Pull-to-refresh support'),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Refresh count: $_refreshCount',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Pull down to refresh!',
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  
                  // Add some content to make scrolling visible
                  ...List.generate(
                    10,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Container(
                        padding: AppSpacing.paddingLG,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        child: Text(
                          'Content item ${index + 1}',
                          style: AppTypography.bodyMedium,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: AppTypography.bodyMedium,
      ),
    );
  }
}

/// Demo screen showcasing the ListScreenWrapper pattern
class ListScreenWrapperDemo extends StatefulWidget {
  const ListScreenWrapperDemo({super.key});

  @override
  State<ListScreenWrapperDemo> createState() => _ListScreenWrapperDemoState();
}

class _ListScreenWrapperDemoState extends State<ListScreenWrapperDemo> {
  bool _isLoading = false;
  bool _hasError = false;
  int _refreshCount = 0;
  final List<String> _items = List.generate(20, (index) => 'Item ${index + 1}');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List Screen Wrapper Demo'),
      ),
      body: Column(
        children: [
          // Control buttons
          Padding(
            padding: AppSpacing.paddingLG,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = !_isLoading;
                      _hasError = false;
                    });
                  },
                  child: Text(_isLoading ? 'Hide Loading' : 'Show Loading'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _hasError = !_hasError;
                      _isLoading = false;
                    });
                  },
                  child: Text(_hasError ? 'Hide Error' : 'Show Error'),
                ),
              ],
            ),
          ),
          const Divider(),
          
          // List screen wrapper demo
          Expanded(
            child: ListScreenWrapper(
              isLoading: _isLoading,
              loadingMessage: 'Loading items...',
              hasError: _hasError,
              errorMessage: 'Failed to load items. Please try again.',
              onRetry: () {
                setState(() {
                  _hasError = false;
                  _isLoading = true;
                });
                
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) {
                    setState(() {
                      _isLoading = false;
                    });
                  }
                });
              },
              onRefresh: () async {
                await Future.delayed(const Duration(seconds: 1));
                setState(() {
                  _refreshCount++;
                });
              },
              child: ListView.builder(
                itemCount: _items.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: AppSpacing.paddingLG,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'List Screen Wrapper',
                            style: AppTypography.displaySmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Refresh count: $_refreshCount',
                            style: AppTypography.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Pull down to refresh!',
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                      ),
                    );
                  }
                  
                  final itemIndex = index - 1;
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text('${itemIndex + 1}'),
                    ),
                    title: Text(_items[itemIndex]),
                    subtitle: Text('Subtitle for ${_items[itemIndex]}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
