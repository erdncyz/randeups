import 'package:flutter/material.dart';
import 'buttons.dart';
import '../../tokens/app_spacing.dart';

/// Demo screen to showcase button components in both themes
/// This is for development/testing purposes only
class ButtonDemo extends StatefulWidget {
  const ButtonDemo({super.key});

  @override
  State<ButtonDemo> createState() => _ButtonDemoState();
}

class _ButtonDemoState extends State<ButtonDemo> {
  bool _isLoading = false;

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Button Components Demo'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Primary Buttons',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.lg),
              
              // Primary button - default
              PrimaryButton(
                text: 'Primary Button',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Primary button pressed')),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              
              // Primary button with icon
              PrimaryButton(
                text: 'With Icon',
                icon: Icons.add,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Button with icon pressed')),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              
              // Primary button - loading
              PrimaryButton(
                text: 'Loading State',
                isLoading: _isLoading,
                onPressed: _simulateLoading,
              ),
              const SizedBox(height: AppSpacing.md),
              
              // Primary button - disabled
              const PrimaryButton(
                text: 'Disabled Button',
                isDisabled: true,
              ),
              
              const SizedBox(height: AppSpacing.xxxl),
              
              const Text(
                'Secondary Buttons',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.lg),
              
              // Secondary button - default
              SecondaryButton(
                text: 'Secondary Button',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Secondary button pressed')),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              
              // Secondary button with icon
              SecondaryButton(
                text: 'With Icon',
                icon: Icons.favorite,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Secondary with icon pressed')),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              
              // Secondary button - loading
              SecondaryButton(
                text: 'Loading State',
                isLoading: _isLoading,
                onPressed: _simulateLoading,
              ),
              const SizedBox(height: AppSpacing.md),
              
              // Secondary button - disabled
              const SecondaryButton(
                text: 'Disabled Button',
                isDisabled: true,
              ),
              
              const SizedBox(height: AppSpacing.xxxl),
              
              const Text(
                'Icon Buttons',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.lg),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButtonWidget(
                    icon: Icons.settings,
                    tooltip: 'Settings',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Settings pressed')),
                      );
                    },
                  ),
                  IconButtonWidget(
                    icon: Icons.favorite,
                    tooltip: 'Favorite',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Favorite pressed')),
                      );
                    },
                  ),
                  IconButtonWidget(
                    icon: Icons.share,
                    tooltip: 'Share',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Share pressed')),
                      );
                    },
                  ),
                  const IconButtonWidget(
                    icon: Icons.delete,
                    tooltip: 'Delete (disabled)',
                    isDisabled: true,
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.xxxl),
              
              const Text(
                'Button Sizes',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.lg),
              
              PrimaryButton(
                text: 'Custom Width',
                width: 200,
                onPressed: () {},
              ),
              const SizedBox(height: AppSpacing.md),
              
              PrimaryButton(
                text: 'Full Width',
                width: double.infinity,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
