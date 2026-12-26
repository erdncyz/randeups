import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/kit.dart';
import 'auth_layout.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// İlk açılış: ne işe yaradığını göster, kayda ya da girişe yönlendir.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _go(BuildContext context, Widget page) {
    // Geri dönülürse giriş ekranı görünsün; karşılama bir daha çıkmaz.
    final session = context.read<Session>();
    if (page is RegisterScreen) {
      context.push(page).then((_) => session.finishWelcome());
    } else {
      session.finishWelcome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final wide = context.isWide;
    final copy = [
      if (!wide) ...[
        Text(
            context.t('Randevun, iki dokunuş uzakta.',
                'Your next appointment, two taps away.'),
            style: txt(33, 800, c.textPrimary, height: 1.12, spacing: -1)),
        const SizedBox(height: 12),
        Text(
            context.t(
                'Bir arkadaşının ya da işletmenin boş saatini seç, onayını al. Kendi takvimini de başkalarına aç.',
                'Pick an open time with a friend or a business and get confirmed. Open your own calendar to others too.'),
            style: txt(16, 500, c.textSecondary, height: 1.5)),
      ] else
        Text(context.t('Hoş geldin', 'Welcome'),
            style: txt(33, 800, c.textPrimary, spacing: -1)),
      const SizedBox(height: 28),
      AppButton(context.t('Hesap oluştur', 'Create account'),
          onPressed: () => _go(context, const RegisterScreen())),
      const SizedBox(height: 12),
      AppButton(context.t('Giriş yap', 'Sign in'),
          kind: ButtonKind.outline,
          onPressed: () => _go(context, const LoginScreen())),
    ];
    if (wide) return AuthLayout(children: copy);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(children: [
                      Wordmark(),
                      Spacer(),
                      LanguageToggle(),
                    ]),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: const HeroPanel(
                        padding: EdgeInsets.fromLTRB(16, 30, 16, 30),
                        child: Center(child: DayPreview()),
                      ),
                    ),
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: copy),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
