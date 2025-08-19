import 'package:flutter/material.dart';
import 'floating_settings_panel.dart';

class PageWithFloatingSettings extends StatelessWidget {
  final Widget child;
  final bool showFloatingSettings;

  const PageWithFloatingSettings({
    super.key,
    required this.child,
    this.showFloatingSettings = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (showFloatingSettings) const FloatingSettingsPanel(),
      ],
    );
  }
}
