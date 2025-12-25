import 'package:flutter/material.dart';
import '../widgets/banner_ad_widget.dart';
import '../design_system/tokens/app_spacing.dart';

class PageWithFloatingSettings extends StatelessWidget {
  final Widget child;
  final bool showFloatingSettings;
  final bool showBannerAd;

  const PageWithFloatingSettings({
    super.key,
    required this.child,
    this.showFloatingSettings = true,
    this.showBannerAd = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!showBannerAd) {
      return child;
    }

    // Eğer child zaten bir Scaffold ise, onun body'sini wrap edelim
    if (child is Scaffold) {
      final scaffold = child as Scaffold;
      return Scaffold(
        key: scaffold.key,
        appBar: scaffold.appBar,
        body: Column(
          children: [
            Expanded(
              child: scaffold.body ?? const SizedBox(),
            ),
            // Banner Ad at the bottom
            Container(
              color: scaffold.backgroundColor ??
                  Theme.of(context).scaffoldBackgroundColor,
              child: SafeArea(
                top: false,
                child: const BannerAdWidget(
                  margin: EdgeInsets.all(AppSpacing.sm),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: scaffold.floatingActionButton,
        floatingActionButtonLocation: scaffold.floatingActionButtonLocation,
        floatingActionButtonAnimator: scaffold.floatingActionButtonAnimator,
        persistentFooterButtons: scaffold.persistentFooterButtons,
        drawer: scaffold.drawer,
        endDrawer: scaffold.endDrawer,
        bottomNavigationBar: scaffold.bottomNavigationBar,
        bottomSheet: scaffold.bottomSheet,
        backgroundColor: scaffold.backgroundColor,
        resizeToAvoidBottomInset: scaffold.resizeToAvoidBottomInset,
        primary: scaffold.primary,
        drawerDragStartBehavior: scaffold.drawerDragStartBehavior,
        extendBody: scaffold.extendBody,
        extendBodyBehindAppBar: scaffold.extendBodyBehindAppBar,
        drawerScrimColor: scaffold.drawerScrimColor,
        drawerEdgeDragWidth: scaffold.drawerEdgeDragWidth,
        drawerEnableOpenDragGesture: scaffold.drawerEnableOpenDragGesture,
        endDrawerEnableOpenDragGesture: scaffold.endDrawerEnableOpenDragGesture,
      );
    }

    // Eğer child Scaffold değilse, onu Scaffold ile wrap edelim
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: child),
          // Banner Ad at the bottom
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SafeArea(
              top: false,
              child: const BannerAdWidget(
                margin: EdgeInsets.all(AppSpacing.sm),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
