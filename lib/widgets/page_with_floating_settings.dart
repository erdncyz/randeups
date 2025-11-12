import 'package:flutter/material.dart';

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
    return child;
  }
}
