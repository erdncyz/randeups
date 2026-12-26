import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../ui/booking_demo.dart';
import '../ui/hero_surface.dart';
import '../ui/kit.dart';

/// Giriş, kayıt ve kurulum ekranlarının ortak yerleşimi. Geniş ekranda
/// yanında marka paneli bulunur.
class AuthLayout extends StatelessWidget {
  final List<Widget> children;
  final bool showBack;
  const AuthLayout({super.key, required this.children, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final form = SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(children: [
            if (showBack)
              IconButton(
                  tooltip: context.t('Geri', 'Back'),
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_rounded))
            else
              const SizedBox(width: 48, height: 48),
            const Spacer(),
            const LanguageToggle(),
          ]),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children),
              ),
            ),
          ),
        ),
      ]),
    );
    return Scaffold(
      backgroundColor: c.background,
      body: context.isWide
          ? Row(children: [
              const Expanded(child: BrandPanel()),
              Expanded(child: form)
            ])
          : form,
    );
  }
}

class LanguageToggle extends StatelessWidget {
  final bool onDark;
  const LanguageToggle({super.key, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final color = onDark ? OnHero.soft : context.c.textSecondary;
    return TextButton.icon(
      onPressed: context.read<LanguageProvider>().toggleLanguage,
      icon: Icon(Icons.language_rounded, size: 18, color: color),
      label: Text(context.english ? 'Türkçe' : 'English',
          style: txt(14, 700, color)),
    );
  }
}

/// Karşılama ve marka panelinin ortak başlığı.
class HeroHeadline extends StatelessWidget {
  final double size;
  const HeroHeadline({super.key, required this.size});

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            context.t('Saatini seç,\ngerisi tamam.',
                'Pick a time.\nYou\'re all set.'),
            style: txt(size, 800, Colors.white,
                height: 1.08, spacing: -size * 0.032)),
        SizedBox(height: size * 0.32),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
              context.t(
                  'Arkadaşının ya da bir işletmenin boş saatini gör, sana uyanı al.',
                  'See when a friend or a business is free and take the time that suits you.'),
              style: txt(
                  (size * 0.36).clamp(16, 20).toDouble(), 500, OnHero.soft,
                  height: 1.5)),
        ),
      ]);
}

class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(20),
        child: ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(32)),
          child: HeroSurface(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wordmark(onDark: true),
                  Spacer(),
                  Center(child: BookingDemo()),
                  Spacer(),
                  HeroHeadline(size: 44),
                ],
              ),
            ),
          ),
        ),
      );
}

class Wordmark extends StatelessWidget {
  final bool onDark;
  final double size;
  const Wordmark({super.key, this.onDark = false, this.size = 30});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandMark(size: size, onDark: onDark),
          SizedBox(width: size * 0.34),
          Text('randeups',
              style: txt(size * 0.76, 800,
                  onDark ? Colors.white : context.c.textPrimary,
                  spacing: -0.6, height: 1)),
        ],
      );
}
