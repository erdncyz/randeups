import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../screens/account_setup_screen.dart';
import '../screens/login_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/shell_screen.dart';
import '../screens/verify_email_screen.dart';
import '../ui/hero_surface.dart';
import '../ui/kit.dart';

/// Oturum durumuna göre kök ekranı seçer.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select<Session, SessionState>((s) => s.state);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      // Giden ekran geçiş bitene kadar altta opak kalır; arada kararma olmaz.
      switchOutCurve: const Threshold(0),
      child: KeyedSubtree(
        key: ValueKey(state),
        child: switch (state) {
          SessionState.loading => const _Splash(),
          SessionState.welcome => const OnboardingScreen(),
          SessionState.signedOut => const LoginScreen(),
          SessionState.verifyEmail => const VerifyEmailScreen(),
          SessionState.setup => const AccountSetupScreen(),
          SessionState.ready => const ShellScreen(),
        },
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final failed = context.select<Session, bool>((s) => s.loadFailed);
    return failed
        ? Scaffold(body: ErrorRetry(onRetry: context.read<Session>().retry))
        : const SplashView();
  }
}
