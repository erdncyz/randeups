import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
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
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: context.read<LanguageProvider>().toggleLanguage,
        icon: Icon(Icons.language_rounded,
            size: 18, color: context.c.textSecondary),
        label: Text(context.english ? 'Türkçe' : 'English',
            style: txt(14, 700, context.c.textSecondary)),
      );
}

class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: HeroPanel(
          radius: 32,
          padding: const EdgeInsets.all(48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Wordmark(onDark: true),
              const Spacer(),
              const Center(child: DayPreview()),
              const Spacer(),
              Text(
                  context.t('Randevun,\niki dokunuş uzakta.',
                      'Your next appointment,\ntwo taps away.'),
                  style:
                      txt(40, 800, Colors.white, height: 1.12, spacing: -1.2)),
              const SizedBox(height: 14),
              Text(
                  context.t(
                      'Boş saatleri gör, seç, onayını al. Telefon trafiği yok.',
                      'See open times, pick one, get confirmed. No phone tag.'),
                  style: txt(17, 500, OnHero.soft, height: 1.5)),
            ],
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

/// Ürünün ne yaptığını gösteren gün çizelgesi (dekoratif).
class DayPreview extends StatelessWidget {
  const DayPreview({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(String time, Widget child) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            SizedBox(
                width: 52, child: Text(time, style: txt(13, 600, OnHero.soft))),
            Expanded(child: child),
          ]),
        );
    Widget block(String title, String sub, Color bg, Color fg) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration:
              BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Expanded(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: txt(14, 700, fg))),
            const SizedBox(width: 8),
            Text(sub, style: txt(12.5, 600, fg.withValues(alpha: 0.8))),
          ]),
        );
    final open = Container(
      height: 42,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: OnHero.faint)),
      child: Text(context.t('Boş', 'Open'), style: txt(13, 600, OnHero.soft)),
    );
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: const Color(0x33031A15),
            border: Border.all(color: const Color(0x1AFFFFFF)),
            borderRadius: BorderRadius.circular(24)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          row(
              '10:00',
              block(context.t('Saç kesimi', 'Haircut'),
                  context.t('30 dk', '30 min'), OnHero.faint, Colors.white)),
          row('10:30', open),
          row(
              '11:00',
              block(context.t('Senin randevun', 'Your appointment'),
                  context.t('45 dk', '45 min'), OnHero.mint, OnHero.bottom)),
          row(
              '12:00',
              block(context.t('Sakal tıraşı', 'Beard trim'),
                  context.t('20 dk', '20 min'), OnHero.faint, Colors.white)),
        ]),
      ),
    );
  }
}
