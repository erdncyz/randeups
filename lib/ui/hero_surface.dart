import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';

/// Açılış ve karşılamanın ortak zemini: ekranı kaplayan çam yüzey ve logodan
/// gelen halkalar. Açık/koyu temada aynıdır, açılıştan karşılamaya kesintisiz
/// geçilir.
class HeroSurface extends StatelessWidget {
  final Widget child;
  const HeroSurface({super.key, required this.child});

  /// iOS, Android ve web açılış ekranlarının düz rengi (geçişin orta tonu).
  static const flat = Color(0xFF0D443A);

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent),
        child: Material(
          color: flat,
          child: DecoratedBox(
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [OnHero.top, OnHero.bottom])),
            child: CustomPaint(
                painter: const _SurfaceRings(),
                child: SizedBox.expand(child: child)),
          ),
        ),
      );
}

class _SurfaceRings extends CustomPainter {
  const _SurfaceRings();

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide.clamp(320.0, 900.0);
    final center = Offset(size.width * 0.96, size.height * 0.16);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
          center,
          unit * (0.26 + i * 0.21),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = unit * 0.075
            ..color = Colors.white.withValues(alpha: 0.05 - i * 0.009));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Uygulama açılışı. İşaret, yerel açılış ekranındakiyle aynı yerde ve boyda
/// başlar; ad altında belirir. Bekleme uzarsa noktalar görünür.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  static const markSize = 88.0;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double at(double from, double to, [Curve curve = Curves.easeOutCubic]) =>
        curve.transform(
            ((_controller.value - from) / (to - from)).clamp(0.0, 1.0));
    return HeroSurface(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Stack(alignment: Alignment.center, children: [
          const BrandMark(size: SplashView.markSize, onDark: true),
          Transform.translate(
            offset: Offset(0, 84 + 10 * (1 - at(0.02, 0.26))),
            child: Opacity(
              opacity: at(0.02, 0.26),
              child: Text('randeups',
                  textScaler: TextScaler.noScaling,
                  style: txt(30, 800, Colors.white, spacing: -1, height: 1)),
            ),
          ),
          Positioned(
            bottom: 72,
            child: Opacity(
                opacity: at(0.7, 1),
                child: Semantics(
                    label: context.t('Yükleniyor', 'Loading'),
                    child: const LoadingDots(color: OnHero.mint, size: 8))),
          ),
        ]),
      ),
    );
  }
}
