import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kit.dart';

// ------------------------------------------------------------------ Marka

/// Logodaki işaret (açık çember + yükselen ok). [progress] 1'den küçükse
/// çizgiler o orana kadar çizilir.
class BrandMark extends StatelessWidget {
  final double size;
  final double progress;
  final bool onDark;
  const BrandMark(
      {super.key, this.size = 40, this.progress = 1, this.onDark = false});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Randeups',
        child: CustomPaint(
            size: Size.square(size),
            painter: _BrandPainter(progress, onDark || context.isDark)),
      );
}

class _BrandPainter extends CustomPainter {
  final double progress;
  final bool onDark;
  const _BrandPainter(this.progress, this.onDark);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 60;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: onDark
                  ? const [Color(0xFF3FBF97), Color(0xFFA6F5D8)]
                  : const [Color(0xFF0B4438), Color(0xFF1FA37F)])
          .createShader(Offset.zero & size);
    final circle = Path()
      ..moveTo(45 * s, 50 * s)
      ..cubicTo(41 * s, 53 * s, 36 * s, 55 * s, 30 * s, 55 * s)
      ..cubicTo(16 * s, 55 * s, 5 * s, 44 * s, 5 * s, 30 * s)
      ..cubicTo(5 * s, 16 * s, 16 * s, 5 * s, 30 * s, 5 * s);
    final shaft = Path()
      ..moveTo(29 * s, 39 * s)
      ..lineTo(55 * s, 13 * s);
    final head = Path()
      ..moveTo(38 * s, 13 * s)
      ..lineTo(55 * s, 13 * s)
      ..lineTo(55 * s, 30 * s);
    if (progress >= 1) {
      canvas
        ..drawPath(circle, paint)
        ..drawPath(shaft, paint)
        ..drawPath(head, paint);
      return;
    }
    void part(Path path, double from, double to) {
      final t = ((progress - from) / (to - from)).clamp(0.0, 1.0);
      if (t == 0) return;
      for (final m in path.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * t), paint);
      }
    }

    part(circle, 0, 0.6);
    part(shaft, 0.55, 0.85);
    part(head, 0.8, 1);
  }

  @override
  bool shouldRepaint(covariant _BrandPainter old) =>
      old.progress != progress || old.onDark != onDark;
}

/// Çizilip silinen marka işareti: açılış ve tam sayfa bekleme.
class BrandLoader extends StatefulWidget {
  final double size;
  const BrandLoader({super.key, this.size = 64});

  @override
  State<BrandLoader> createState() => _BrandLoaderState();
}

class _BrandLoaderState extends State<BrandLoader>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context)
        ? _controller.stop()
        : _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.t('Yükleniyor', 'Loading'),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (!_controller.isAnimating) return BrandMark(size: widget.size);
            final t = _controller.value;
            // Çiz, kısa bekle, yumuşakça sil.
            final draw =
                Curves.easeInOutCubic.transform((t / 0.55).clamp(0.0, 1.0));
            final fade = 1 - ((t - 0.84) / 0.16).clamp(0.0, 1.0);
            return Opacity(
                opacity: fade,
                child: BrandMark(size: widget.size, progress: draw));
          },
        ),
      );
}

/// Düğmede metnin yerini alan üç nokta.
class LoadingDots extends StatefulWidget {
  final Color color;
  final double size;
  const LoadingDots({super.key, required this.color, this.size = 7});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1000))
    ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.t('Bekle', 'Please wait'),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 3; i++)
              Builder(builder: (_) {
                final wave = math.max(0.0,
                    math.sin((_controller.value - i * 0.14) * 2 * math.pi));
                return Container(
                  width: widget.size,
                  height: widget.size,
                  margin: EdgeInsets.symmetric(horizontal: widget.size * 0.36),
                  transform: Matrix4.translationValues(
                      0, -wave * widget.size * 0.6, 0),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          widget.color.withValues(alpha: 0.45 + wave * 0.55)),
                );
              }),
          ]),
        ),
      );
}

/// İçerik ilk geldiğinde iskeletin yerine yumuşakça geçsin.
class FadeIn extends StatelessWidget {
  final Widget child;
  const FadeIn({super.key, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        builder: (_, v, child) => Opacity(opacity: v, child: child),
        child: child,
      );
}

// ------------------------------------------------------------------ İskeletler

/// Altındaki kemiklerin üzerinden ışık geçirir.
class Shimmer extends StatefulWidget {
  final Widget child;
  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context)
        ? _controller.stop()
        : _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final base = dark ? const Color(0xFF1C2A26) : const Color(0xFFE3EBE7);
    final light = dark ? const Color(0xFF2A3C36) : const Color(0xFFF4F8F6);
    return Semantics(
      label: context.t('Yükleniyor', 'Loading'),
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (_, child) => ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (rect) => LinearGradient(
              begin: const Alignment(-1, -0.25),
              end: const Alignment(1, 0.25),
              colors: [base, light, base],
              stops: const [0.3, 0.5, 0.7],
              transform: _Sweep(_controller.value * 2.4 - 1.2),
            ).createShader(rect),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Sweep extends GradientTransform {
  final double shift;
  const _Sweep(this.shift);
  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * shift, 0, 0);
}

/// İskelet parçası; rengi [Shimmer] verir.
class Bone extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  const Bone({super.key, this.width, required this.height, this.radius = 7});

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
            color: context.c.border,
            borderRadius: BorderRadius.circular(radius)),
      );
}

enum SkeletonKind { person, appointment, row, home, detail, profile, chat }

/// Gelecek ekranın biçimini gösteren iskelet.
class ListSkeleton extends StatelessWidget {
  final int count;
  final SkeletonKind kind;
  final EdgeInsetsGeometry padding;
  const ListSkeleton(
      {super.key,
      this.count = 5,
      this.kind = SkeletonKind.row,
      this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 20)});

  @override
  Widget build(BuildContext context) {
    // Kart çerçevesi ışık almasın diye her kartın içi ayrı parlar.
    Widget card(Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(child: Shimmer(child: child)));

    Widget lines(double a, double b, {double gap = 9}) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FractionallySizedBox(
                  widthFactor: a, child: const Bone(height: 14)),
              SizedBox(height: gap),
              FractionallySizedBox(
                  widthFactor: b, child: const Bone(height: 11)),
            ]);

    Widget row(int i, double size, {double radius = 40}) => Row(children: [
          Bone(width: size, height: size, radius: radius),
          const SizedBox(width: 14),
          Expanded(child: lines(i.isEven ? 0.62 : 0.48, i.isEven ? 0.86 : 0.7)),
        ]);

    Widget appointment(int i) => Row(children: [
          const Column(children: [
            Bone(width: 46, height: 16),
            SizedBox(height: 8),
            Bone(width: 34, height: 11),
          ]),
          const SizedBox(width: 24),
          Expanded(child: lines(i.isEven ? 0.7 : 0.55, 0.42)),
          const Bone(width: 72, height: 24, radius: 12),
        ]);

    final children = switch (kind) {
      SkeletonKind.person => [
          for (var i = 0; i < count; i++) card(row(i, 54, radius: 16))
        ],
      SkeletonKind.appointment => [
          for (var i = 0; i < count; i++) card(appointment(i))
        ],
      SkeletonKind.row => [
          for (var i = 0; i < count; i++)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Shimmer(child: row(i, 48)))
        ],
      SkeletonKind.home => [
          const Shimmer(child: Bone(height: 208, radius: 28)),
          const SizedBox(height: 32),
          const Align(
              alignment: Alignment.centerLeft,
              child: Shimmer(child: Bone(width: 140, height: 16))),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++) card(appointment(i)),
        ],
      SkeletonKind.detail => [
          const Shimmer(child: Bone(height: 218, radius: 28)),
          const SizedBox(height: 14),
          card(row(0, 46)),
          card(lines(0.5, 0.8)),
        ],
      SkeletonKind.profile => [
          const Shimmer(child: Bone(height: 118, radius: 28)),
          const SizedBox(height: 22),
          const Shimmer(
              child: Column(children: [
            Bone(width: 96, height: 96, radius: 48),
            SizedBox(height: 18),
            Bone(width: 180, height: 20),
            SizedBox(height: 12),
            Bone(width: 240, height: 12),
            SizedBox(height: 28),
            Bone(height: 54, radius: 17),
          ])),
          const SizedBox(height: 28),
          for (var i = 0; i < 3; i++) card(lines(0.5, 0.3)),
        ],
      SkeletonKind.chat => [
          for (final (w, mine) in const [
            (0.56, false),
            (0.4, false),
            (0.5, true),
            (0.62, false),
            (0.34, true),
            (0.48, true)
          ])
            Align(
              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: w,
                child: const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Shimmer(child: Bone(height: 44, radius: 20))),
              ),
            ),
        ],
    };
    return ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        shrinkWrap: true,
        reverse: kind == SkeletonKind.chat,
        children: children);
  }
}
