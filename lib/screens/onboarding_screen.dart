import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/booking_demo.dart';
import '../ui/hero_surface.dart';
import '../ui/kit.dart';
import 'auth_layout.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Karşılama: ne işe yaradığını canlı göster, kayda ya da girişe yönlendir.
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
    final wide = context.isWide;
    return HeroSurface(
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: wide
                ? const EdgeInsets.fromLTRB(56, 28, 44, 0)
                : const EdgeInsets.fromLTRB(24, 10, 12, 0),
            child: const Row(children: [
              Wordmark(onDark: true),
              Spacer(),
              LanguageToggle(onDark: true),
            ]),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: wide ? _wide(context, box) : _phone(context, box),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  List<Widget> _buttons(BuildContext context) => [
        AppButton(context.t('Hesap oluştur', 'Create account'),
            kind: ButtonKind.mint,
            onPressed: () => _go(context, const RegisterScreen())),
        const SizedBox(width: 12, height: 12),
        AppButton(context.t('Giriş yap', 'Sign in'),
            kind: ButtonKind.glass,
            onPressed: () => _go(context, const LoginScreen())),
      ];

  Widget _phone(BuildContext context, BoxConstraints box) {
    final short = box.maxHeight < 660;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, short ? 8 : 20, 24, 20),
      child:
          Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const BookingDemo(),
        Padding(
          padding: EdgeInsets.only(top: short ? 22 : 32),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            HeroHeadline(size: short ? 35 : 43),
            SizedBox(height: short ? 20 : 28),
            ..._buttons(context),
          ]),
        ),
      ]),
    );
  }

  Widget _wide(BuildContext context, BoxConstraints box) {
    final roomy = box.maxWidth >= 1100;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1240),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(
                flex: 6,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeroHeadline(size: roomy ? 68 : 50),
                      const SizedBox(height: 36),
                      Wrap(spacing: 12, runSpacing: 12, children: [
                        for (final b
                            in _buttons(context).whereType<AppButton>())
                          SizedBox(width: 190, child: b),
                      ]),
                    ]),
              ),
              const SizedBox(width: 40),
              Expanded(
                flex: 5,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: roomy ? 470 : 400),
                    child: const FittedBox(
                        child: SizedBox(width: 400, child: BookingDemo())),
                  ),
                ),
              ),
            ]),
            if (box.maxHeight >= 640) ...[
              const SizedBox(height: 72),
              const Divider(color: OnHero.faint, height: 1),
              const SizedBox(height: 28),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _fact(
                    context.t('Kişiler ve işletmeler', 'People and businesses'),
                    context.t('Kahve de saç kesimi de aynı yerden alınır.',
                        'Coffee or a haircut, booked in the same place.')),
                const SizedBox(width: 40),
                _fact(
                    context.t('Senin de takvimin', 'Your calendar too'),
                    context.t('Boş saatlerini aç, onlar da senden alsın.',
                        'Open your free hours and let others book you.')),
                const SizedBox(width: 40),
                _fact(
                    context.t('Aranızda kalır', 'Stays between you'),
                    context.t('Randevunu yalnızca iki taraf görür.',
                        'Only the two of you see the appointment.')),
              ]),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _fact(String title, String text) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: txt(16.5, 700, Colors.white)),
          const SizedBox(height: 4),
          Text(text, style: txt(15, 500, OnHero.soft, height: 1.5)),
        ]),
      );
}
