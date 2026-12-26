import 'package:flutter/material.dart';

import 'kit.dart';

/// Karşılamadaki canlı örnek: kişi ya da işletme seçilir, saate dokunulur,
/// randevu onaylanır. Dekoratiftir; hareket azaltılmışsa son hali durur.
class BookingDemo extends StatefulWidget {
  const BookingDemo({super.key});

  @override
  State<BookingDemo> createState() => _BookingDemoState();
}

class _Scene {
  final String initials;
  final (String, String) name;
  final (String, String) what;
  final List<String> times;
  final int pick;
  final int taken;
  final bool business;
  final Color bg, fg;
  const _Scene(this.initials, this.name, this.what, this.times, this.pick,
      this.taken, this.business, this.bg, this.fg);
}

const _scenes = [
  _Scene(
      'SK',
      ('Selin Koç', 'Selin Koç'),
      ('Kahve', 'Coffee'),
      ['14:30', '15:00', '16:00', '17:30'],
      2,
      1,
      false, //
      Color(0xFFF6DEE0),
      Color(0xFF96333F)),
  _Scene(
      'MM',
      ('Mavi Makas', 'Mavi Makas'),
      ('Saç kesimi', 'Haircut'),
      ['10:00', '11:30', '13:00', '15:30'],
      1,
      0,
      true, //
      Color(0xFFDDEAF2),
      Color(0xFF1F5F7A)),
  _Scene(
      'MA',
      ('Mert Aydın', 'Mert Aydın'),
      ('Fotoğraf çekimi', 'Photo shoot'),
      ['09:30', '12:00', '14:00', '18:00'],
      3,
      2,
      false, //
      Color(0xFFFBE7CF),
      Color(0xFF8A4B08)),
  _Scene(
      'DP',
      ('Denge Pilates', 'Denge Pilates'),
      ('Birebir ders', 'Private class'), //
      ['08:30', '10:30', '17:00', '19:00'],
      0,
      3,
      true, //
      Color(0xFFE9EDCF),
      Color(0xFF56621B)),
];

class _BookingDemoState extends State<BookingDemo>
    with SingleTickerProviderStateMixin {
  static const _each = Duration(milliseconds: 3800);
  late final _controller =
      AnimationController(vsync: this, duration: _each * _scenes.length);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.7 / _scenes.length;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final position = _controller.value * _scenes.length;
              final index = position.floor() % _scenes.length;
              return _frame(context, index, position - position.floor());
            },
          ),
        ),
      );

  Widget _frame(BuildContext context, int index, double t) {
    double at(double from, double to) => Curves.easeOutCubic
        .transform(((t - from) / (to - from)).clamp(0.0, 1.0));
    final scene = _scenes[index];
    // Kişi değişirken kartın yalnızca içeriği tazelenir; çerçeve yerinde durur.
    final shown = at(0, 0.06) * (1 - at(0.96, 1));
    final picked = at(0.34, 0.42);
    final confirmed = at(0.52, 0.64);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < _scenes.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: _face(_scenes[i], i == index),
          ),
      ]),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FBF9),
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
                color: Color(0x66031A15), blurRadius: 44, offset: Offset(0, 22))
          ],
        ),
        child: Opacity(
          opacity: shown,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(context.t(scene.name.$1, scene.name.$2),
                          txt(19, 800, _ink, spacing: -0.5, height: 1.25)),
                      _line(context.t(scene.what.$1, scene.what.$2),
                          txt(14.5, 600, _muted)),
                    ]),
              ),
              const SizedBox(width: 12),
              _line(context.t('Yarın', 'Tomorrow'), txt(14.5, 700, _pine)),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              for (var i = 0; i < scene.times.length; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                Expanded(child: _slot(scene, i, picked)),
              ],
            ]),
            const SizedBox(height: 14),
            _status(context, scene, confirmed),
          ]),
        ),
      ),
    ]);
  }

  static const _ink = Color(0xFF13231E);
  static const _muted = Color(0xFF5A6D66);
  static const _pine = Color(0xFF0F5C4D);

  Widget _line(String text, TextStyle style) => Text(text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textScaler: TextScaler.noScaling,
      style: style);

  /// İşletmeler köşeli, kişiler yuvarlak; uygulamadaki avatarlarla aynı dil.
  Widget _face(_Scene s, bool active) {
    final radius = s.business ? 16.0 : 40.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius + 5),
        border: Border.all(
            width: 2.5, color: active ? OnHero.mint : Colors.transparent),
      ),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 320),
        scale: active ? 1 : 0.84,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: s.bg, borderRadius: BorderRadius.circular(radius)),
          child: _line(s.initials, txt(17, 800, s.fg)),
        ),
      ),
    );
  }

  Widget _slot(_Scene s, int i, double picked) {
    final on = i == s.pick ? picked : 0.0;
    final taken = i == s.taken;
    // Dokunuş anında hafifçe basılır.
    final press = 1 - 0.07 * (on * (1 - on) * 4);
    return Transform.scale(
      scale: press,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              Color.lerp(taken ? Colors.transparent : Colors.white, _pine, on),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
              color: taken
                  ? Colors.transparent
                  : Color.lerp(const Color(0xFFD6E1DC), _pine, on)!),
        ),
        child: _line(
            s.times[i],
            txt(
                    14.5,
                    taken ? 500 : 700,
                    taken
                        ? const Color(0xFF93A39D)
                        : Color.lerp(_ink, Colors.white, on)!)
                .copyWith(
                    decoration: taken ? TextDecoration.lineThrough : null)),
      ),
    );
  }

  Widget _status(BuildContext context, _Scene s, double confirmed) => SizedBox(
        height: 44,
        child: Stack(alignment: Alignment.center, children: [
          Opacity(
            opacity: 1 - confirmed,
            child: _line(
                context.t('Sana uyan saate dokun', 'Tap a time that works'),
                txt(14, 600, _muted)),
          ),
          Opacity(
            opacity: confirmed,
            child: Transform.translate(
              offset: Offset(0, 8 * (1 - confirmed)),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: const Color(0xFFD5F5E8),
                    borderRadius: BorderRadius.circular(13)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 19, color: _pine),
                  const SizedBox(width: 8),
                  _line(
                      context.t('Onaylandı, yarın ${s.times[s.pick]}',
                          'Confirmed, tomorrow ${s.times[s.pick]}'),
                      txt(14.5, 700, _pine)),
                ]),
              ),
            ),
          ),
        ]),
      );
}
