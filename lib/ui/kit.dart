import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../design_system/tokens/app_colors.dart';
import '../models/user_model.dart';
import '../services/app_exception.dart';
import 'feedback.dart';
import 'loading.dart';

export 'feedback.dart';
export 'loading.dart';

// ------------------------------------------------------------------ Bağlam

/// İçerik belirirken arkadaki sayfa ya da siyah pencere görünmesin diye
/// her sayfa dolu zeminle açılır.
MaterialPageRoute<T> pageRoute<T>(Widget page) => MaterialPageRoute<T>(
    builder: (c) => ColoredBox(color: c.c.background, child: page));

extension UiContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  AppColors get c => AppColors(isDark: isDark);

  bool get english => Localizations.localeOf(this).languageCode == 'en';
  String t(String tr, String en) => english ? en : tr;
  String get lang => english ? 'en' : 'tr';

  bool get isWide => MediaQuery.sizeOf(this).width >= 900;

  Future<T?> push<T>(Widget page) =>
      Navigator.of(this).push<T>(pageRoute(page));

  void toast(String message, {bool error = false}) => showToast(
        Overlay.of(this, rootOverlay: true),
        message: message,
        icon: error ? Icons.priority_high_rounded : Icons.check_rounded,
        color: (c) => error ? c.error : c.success,
        stay: Duration(milliseconds: error ? 4200 : 2600),
      );

  String errorText(Object e) => e is AppException
      ? t(e.tr, e.en)
      : t('Bir şeyler ters gitti. Tekrar dene.',
          'Something went wrong. Please try again.');

  void toastError(Object e) {
    if (e is CancelledException) return;
    if (e is! AppException) debugPrint('Unexpected error: $e');
    toast(errorText(e), error: true);
  }
}

extension BrandColors on AppColors {
  /// Koyu zeminde metin/ikon olarak okunabilen marka rengi.
  Color get link => isDark ? primaryLight : primary;
  Color get brandSoft =>
      isDark ? const Color(0xFF173A31) : const Color(0xFFDDF0E8);
  Color get businessTone => isDark ? secondaryLight : secondary;
  Color get businessSoft =>
      isDark ? const Color(0xFF17323E) : const Color(0xFFE0EDF3);

  /// Bir rengin zemin olarak kullanılan temiz, soluk hali. Saydamlık vermek
  /// koyu renkleri grileştirdiği için ton korunarak açılır.
  Color wash(Color color) {
    if (isDark) return color.withValues(alpha: 0.17);
    final h = HSLColor.fromColor(color);
    return h
        .withLightness(0.925)
        .withSaturation((h.saturation * 0.75).clamp(0.0, 0.7))
        .toColor();
  }

  /// Açık temada kartları zeminden ayıran yumuşak gölge; koyuda çizgi yeter.
  List<BoxShadow> get lift => isDark
      ? const []
      : const [
          BoxShadow(
              color: Color(0x0A0B3A30), blurRadius: 3, offset: Offset(0, 1)),
          BoxShadow(
              color: Color(0x0D0B3A30), blurRadius: 24, offset: Offset(0, 10)),
        ];
}

/// Koyu çam zeminin üstündeki renkler; iki temada da aynı.
abstract final class OnHero {
  static const top = Color(0xFF12574A);
  static const bottom = Color(0xFF08312A);
  static const soft = Color(0xFFB4D4C9);
  static const faint = Color(0x24FFFFFF);
  static const mint = Color(0xFF8FF0CD);
  static const apricot = Color(0xFFFFC98A);
}

/// Öne çıkan bilgi için koyu çam yüzey. Köşedeki halkalar logodan gelir.
class HeroPanel extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  const HeroPanel(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(22),
      this.radius = 28});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: context.isDark
              ? null
              : const [
                  BoxShadow(
                      color: Color(0x330B3A30),
                      blurRadius: 28,
                      offset: Offset(0, 14)),
                ],
        ),
        child: Material(
          type: MaterialType.transparency,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [OnHero.top, OnHero.bottom])),
            child: InkWell(
              onTap: onTap,
              child: CustomPaint(
                  painter: const _RingsPainter(),
                  child: Padding(padding: padding, child: child)),
            ),
          ),
        ),
      );
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width - 26, 18);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
          center,
          58.0 + i * 46,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 18
            ..color = Colors.white.withValues(alpha: 0.05 - i * 0.011));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Renkli zeminli küçük ikon kutusu.
class IconChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconChip(this.icon, {super.key, required this.color, this.size = 38});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            // Çam yüzeyin üstünde açık renkler saydam zemin ister.
            color: color.computeLuminance() > 0.5
                ? color.withValues(alpha: 0.17)
                : context.c.wash(color),
            borderRadius: BorderRadius.circular(size * 0.34)),
        child: Icon(icon, size: size * 0.52, color: color),
      );
}

TextStyle txt(double size, int weight, Color color,
        {double height = 1.35, double spacing = 0}) =>
    TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      color: color,
      height: height,
      letterSpacing: spacing,
    );

// ------------------------------------------------------------------ Biçimler

String fmtTime(BuildContext c, DateTime d) =>
    DateFormat('HH:mm', c.lang).format(d);
String fmtDay(BuildContext c, DateTime d) =>
    DateFormat(c.english ? 'EEEE, MMMM d' : 'd MMMM EEEE', c.lang).format(d);
String fmtShort(BuildContext c, DateTime d) =>
    DateFormat(c.english ? 'MMM d' : 'd MMM', c.lang).format(d);

String fmtRelativeDay(BuildContext c, DateTime d) {
  final now = DateTime.now();
  final diff = DateTime.utc(d.year, d.month, d.day)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
  if (diff == 0) return c.t('Bugün', 'Today');
  if (diff == 1) return c.t('Yarın', 'Tomorrow');
  if (diff == -1) return c.t('Dün', 'Yesterday');
  return fmtDay(c, d);
}

String fmtAgo(BuildContext c, DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return c.t('şimdi', 'now');
  if (diff.inHours < 1)
    return c.t('${diff.inMinutes} dk', '${diff.inMinutes}m');
  if (diff.inDays < 1) return c.t('${diff.inHours} sa', '${diff.inHours}h');
  if (diff.inDays < 7) return c.t('${diff.inDays} g', '${diff.inDays}d');
  return fmtShort(c, d);
}

String fmtDuration(BuildContext c, int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  return [
    if (h > 0) c.t('$h sa', '$h h'),
    if (m > 0) c.t('$m dk', '$m min'),
  ].join(' ');
}

String fmtPrice(BuildContext c, num price) => price == 0
    ? c.t('Ücretsiz', 'Free')
    : '₺${NumberFormat.decimalPattern(c.lang).format(price)}';

List<String> weekdayShort(BuildContext c) => c.english
    ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
    : const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

// ------------------------------------------------------------------ Sayfa

/// Başlığı, geri tuşu ve okunabilir en fazla genişliği olan sayfa iskeleti.
class AppPage extends StatelessWidget {
  final String? title;
  final List<Widget> actions;
  final Widget body;
  final Widget? bottom;
  final double maxWidth;

  const AppPage({
    super.key,
    this.title,
    this.actions = const [],
    required this.body,
    this.bottom,
    this.maxWidth = 640,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // Üstte başka sayfa varken yeniden çizilse de yalnızca kendi yerine baksın.
    final canPop = ModalRoute.canPopOf(context) ?? false;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        automaticallyImplyLeading: false,
        toolbarHeight: 60,
        titleSpacing: canPop ? 4 : 20,
        leadingWidth: 60,
        leading: canPop
            ? IconButton(
                tooltip: context.t('Geri', 'Back'),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(
                    defaultTargetPlatform == TargetPlatform.iOS
                        ? Icons.arrow_back_ios_new_rounded
                        : Icons.arrow_back_rounded,
                    size: 22,
                    color: c.textPrimary),
              )
            : null,
        title: title == null
            ? null
            : Text(title!, style: txt(21, 800, c.textPrimary, spacing: -0.5)),
        actions: [...actions, const SizedBox(width: 8)],
      ),
      body: SafeArea(
          top: false,
          bottom: bottom == null,
          child: Capped(maxWidth: maxWidth, child: body)),
      bottomNavigationBar: bottom == null
          ? null
          : Material(
              color: c.surface,
              child: Container(
                decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.border))),
                child: SafeArea(
                  top: false,
                  child: Capped(
                    maxWidth: maxWidth,
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: SizedBox(width: double.infinity, child: bottom),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class Capped extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final double? heightFactor;
  const Capped(
      {super.key, required this.child, this.maxWidth = 640, this.heightFactor});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        heightFactor: heightFactor,
        child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}

// ------------------------------------------------------------------ Kart

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool outlined;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.outlined = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: outlined && color == null ? c.lift : null),
      child: Material(
        color: color ?? c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: outlined ? BorderSide(color: c.border) : BorderSide.none,
        ),
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 12),
        child: Row(children: [
          Expanded(
              child: Text(text,
                  style: txt(18, 800, context.c.textPrimary, spacing: -0.4))),
          if (action != null)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text(action!, style: txt(14, 700, context.c.link)),
              ),
            ),
        ]),
      );
}

// ------------------------------------------------------------------ Düğmeler

enum ButtonKind { primary, soft, outline, danger, light, mint, glass }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leading;
  final ButtonKind kind;
  final bool loading;
  final bool compact;

  const AppButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.leading,
    this.kind = ButtonKind.primary,
    this.loading = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (bg, fg) = switch (kind) {
      ButtonKind.primary => (c.primary, Colors.white),
      ButtonKind.soft => (c.brandSoft, c.link),
      ButtonKind.outline => (c.surface, c.textPrimary),
      // Koyu çam yüzeyin üstünde.
      ButtonKind.light => (Colors.white, LightColors.primaryDark),
      ButtonKind.mint => (OnHero.mint, const Color(0xFF062A23)),
      ButtonKind.glass => (const Color(0x14FFFFFF), Colors.white),
      ButtonKind.danger => (c.wash(c.error), c.error),
    };
    return SizedBox(
      height: compact ? 46 : 56,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: loading ? bg : c.surfaceVariant,
          disabledForegroundColor: loading ? fg : c.textTertiary,
          padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
          minimumSize: Size.zero,
          elevation: 0,
          textStyle: txt(compact ? 14 : 16, 700, fg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(compact ? 14 : 18),
            side: switch (kind) {
              ButtonKind.outline => BorderSide(color: c.border, width: 1.2),
              ButtonKind.glass =>
                const BorderSide(color: Color(0x52FFFFFF), width: 1.2),
              _ => BorderSide.none,
            },
          ),
        ),
        child: loading
            ? LoadingDots(color: fg)
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 10)],
                  if (icon != null) ...[
                    Icon(icon, size: compact ? 18 : 20),
                    const SizedBox(width: 8)
                  ],
                  Flexible(
                      child: Text(label,
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }
}

/// Dokunma alanı 44 px olan yuvarlak ikon düğmesi, isteğe bağlı sayaçla.
class RoundIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final int badge;
  const RoundIcon(this.icon,
      {super.key, required this.tooltip, required this.onTap, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surface,
        shape: CircleBorder(side: BorderSide(color: c.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
                child: CountBadge(
                    count: badge,
                    child: Icon(icon, size: 22, color: c.textPrimary))),
          ),
        ),
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  final int count;
  final Widget child;
  const CountBadge({super.key, required this.count, required this.child});

  @override
  Widget build(BuildContext context) => Badge(
        isLabelVisible: count > 0,
        backgroundColor: LightColors.error,
        textColor: Colors.white,
        textStyle: txt(10, 800, Colors.white, height: 1.1),
        label: Text(count > 99 ? '99+' : '$count'),
        child: child,
      );
}

// ------------------------------------------------------------------ Form

class AppField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool password;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final String? Function(String)? validator;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final int? maxLength;
  final Iterable<String>? autofill;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? formatters;

  const AppField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.password = false,
    this.keyboard,
    this.action,
    this.validator,
    this.onSubmitted,
    this.onChanged,
    this.maxLines = 1,
    this.maxLength,
    this.autofill,
    this.capitalization = TextCapitalization.none,
    this.formatters,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _hidden = widget.password;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    OutlineInputBorder border(Color color, [double w = 1.2]) =>
        OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: color, width: w));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
            child: Text(widget.label, style: txt(13, 700, c.textSecondary))),
        const SizedBox(height: 6),
        Semantics(
          label: widget.label,
          child: TextFormField(
            controller: widget.controller,
            obscureText: _hidden,
            autocorrect: !widget.password &&
                widget.keyboard != TextInputType.emailAddress,
            enableSuggestions: !widget.password,
            keyboardType: widget.keyboard,
            textInputAction: widget.action ??
                (widget.maxLines > 1
                    ? TextInputAction.newline
                    : TextInputAction.next),
            textCapitalization: widget.capitalization,
            autofillHints: widget.autofill,
            inputFormatters: widget.formatters,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: widget.validator == null
                ? null
                : (v) => widget.validator!(v ?? ''),
            style: txt(16, 500, c.textPrimary),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: txt(16, 500, c.textTertiary),
              counterStyle: txt(12, 500, c.textTertiary),
              errorMaxLines: 2,
              errorStyle: txt(13, 600, c.error),
              filled: true,
              fillColor: c.surface,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              prefixIcon: widget.icon == null
                  ? null
                  : Icon(widget.icon, size: 20, color: c.textTertiary),
              suffixIcon: widget.password
                  ? IconButton(
                      tooltip: _hidden
                          ? context.t('Şifreyi göster', 'Show password')
                          : context.t('Şifreyi gizle', 'Hide password'),
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(
                          _hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                          color: c.textTertiary))
                  : null,
              border: border(c.border),
              enabledBorder: border(c.border),
              focusedBorder: border(c.link, 1.8),
              errorBorder: border(c.error),
              focusedErrorBorder: border(c.error, 1.8),
            ),
          ),
        ),
      ],
    );
  }
}

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  const SearchField(
      {super.key,
      required this.controller,
      required this.hint,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.border));
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: txt(15, 500, c.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: txt(15, 500, c.textTertiary),
        filled: true,
        fillColor: c.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: Icon(Icons.search_rounded, size: 22, color: c.textTertiary),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: context.t('Aramayı temizle', 'Clear search'),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon:
                    Icon(Icons.close_rounded, size: 20, color: c.textTertiary)),
        border: border,
        enabledBorder: border,
        focusedBorder:
            border.copyWith(borderSide: BorderSide(color: c.link, width: 1.8)),
      ),
    );
  }
}

/// Eşit genişlikte seçenekler.
class Segmented<T> extends StatelessWidget {
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  const Segmented(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: c.isDark ? c.surface : const Color(0xFFE3EBE7),
          borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        for (final e in options.entries)
          Expanded(
            child: Semantics(
              button: true,
              selected: e.key == value,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 40,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: e.key == value
                        ? (c.isDark ? c.border : Colors.white)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: e.key == value ? c.lift : null,
                  ),
                  child: Text(e.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: txt(13.5, 700,
                          e.key == value ? c.textPrimary : c.textSecondary)),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class PickChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  const PickChip(this.label,
      {super.key, required this.selected, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primary : c.surface,
        shape: StadiumBorder(
            side: BorderSide(color: selected ? c.primary : c.border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[
                Icon(icon,
                    size: 17, color: selected ? OnHero.mint : c.textSecondary),
                const SizedBox(width: 7),
              ],
              Text(label,
                  style: txt(14, 700, selected ? Colors.white : c.textPrimary)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Liste satırları

/// Ayar satırlarını tek kartta gruplar.
class TileGroup extends StatelessWidget {
  final List<Widget> children;
  const TileGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) => AppCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: context.c.border),
            children[i],
          ]
        ]),
      );
}

class AppTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  const AppTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 62),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            if (icon != null) ...[
              IconChip(icon!, color: danger ? c.error : c.link),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      style: txt(15, 600, danger ? c.error : c.textPrimary)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: txt(13, 500, c.textSecondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing ??
                (onTap == null || danger
                    ? const SizedBox.shrink()
                    : Icon(Icons.chevron_right_rounded, color: c.textTertiary)),
          ]),
        ),
      ),
    );
  }
}

class SwitchTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SwitchTile(
      {super.key,
      this.icon,
      required this.title,
      this.subtitle,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: AppTile(
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: () => onChanged(!value),
          trailing: Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeTrackColor: context.c.primary),
        ),
      );
}

// ------------------------------------------------------------------ Kişi

final _photoCache = <String, Uint8List>{};

class Avatar extends StatelessWidget {
  final UserModel? user;
  final double size;
  const Avatar(this.user, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final business = user?.isBusiness ?? false;
    final name = (user?.displayName ?? '').trim();
    final initials = name.isEmpty
        ? '?'
        : name
            .split(RegExp(r'\s+'))
            .take(2)
            .map((w) => w.characters.first)
            .join()
            .toUpperCase();
    final (bg, fg) = _tint(user?.id ?? '', c.isDark);
    final fallback = Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(initials,
          textScaler: TextScaler.noScaling, style: txt(size * 0.36, 800, fg)),
    );
    // İşletmeler köşeli, kişiler yuvarlak: listede bir bakışta ayrılır.
    return ClipRRect(
      borderRadius: BorderRadius.circular(business ? size * 0.28 : size),
      child: SizedBox.square(dimension: size, child: _photo(fallback)),
    );
  }

  /// Fotoğrafı olmayan herkes kimliğine bağlı, hep aynı kalan bir renk alır.
  static (Color, Color) _tint(String id, bool dark) {
    const tones = [
      (Color(0xFFD9EEE5), Color(0xFF0F5C4D)),
      (Color(0xFFDDEAF2), Color(0xFF1F5F7A)),
      (Color(0xFFFBE7CF), Color(0xFF8A4B08)),
      (Color(0xFFF6DEE0), Color(0xFF96333F)),
      (Color(0xFFE7E3F3), Color(0xFF57468C)),
      (Color(0xFFE9EDCF), Color(0xFF56621B)),
    ];
    final (light, deep) = tones[
        id.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0xFFFF) % tones.length];
    return dark
        ? (Color.lerp(deep, Colors.black, 0.25)!, light)
        : (light, deep);
  }

  Widget _photo(Widget fallback) {
    final url = user?.photoURL;
    if (url == null || url.isEmpty) return fallback;
    if (url.startsWith('data:image/')) {
      try {
        final bytes = _photoCache[url] ??= base64Decode(url.split(',').last);
        return Image.memory(bytes,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => fallback);
      } catch (_) {
        return fallback;
      }
    }
    return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => fallback);
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Pill(this.text, {super.key, required this.color, this.icon});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: ShapeDecoration(
            color: context.c.wash(color), shape: const StadiumBorder()),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4)
          ],
          Flexible(
              child: Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(12, 700, color))),
        ]),
      );
}

// ------------------------------------------------------------------ Durumlar

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onAction;
  const EmptyView(
      {super.key,
      required this.icon,
      required this.title,
      required this.message,
      this.action,
      this.onAction});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 104,
            height: 104,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.brandSoft, width: 10)),
            child: Container(
              width: 68,
              height: 68,
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: c.brandSoft),
              child: Icon(icon, size: 32, color: c.link),
            ),
          ),
          const SizedBox(height: 22),
          Text(title,
              textAlign: TextAlign.center,
              style: txt(19, 800, c.textPrimary, spacing: -0.4)),
          const SizedBox(height: 6),
          Text(message,
              textAlign: TextAlign.center,
              style: txt(14.5, 500, c.textSecondary, height: 1.5)),
          if (action != null) ...[
            const SizedBox(height: 20),
            AppButton(action!,
                onPressed: onAction, kind: ButtonKind.soft, compact: true),
          ],
        ]),
      ),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  final VoidCallback? onRetry;
  const ErrorRetry({super.key, this.onRetry});
  @override
  Widget build(BuildContext context) => EmptyView(
        icon: Icons.cloud_off_rounded,
        title: context.t('Yüklenemedi', "Couldn't load"),
        message: context.t('Bağlantını kontrol edip tekrar dene.',
            'Check your connection and try again.'),
        action: onRetry == null ? null : context.t('Tekrar dene', 'Try again'),
        onAction: onRetry,
      );
}

/// Akış için yükleniyor / hata / veri durumlarını tek yerden yönetir.
class StreamView<T> extends StatefulWidget {
  final Stream<T> Function() stream;
  final Widget Function(BuildContext, T) builder;
  final Widget? loading;
  const StreamView(
      {super.key, required this.stream, required this.builder, this.loading});

  @override
  State<StreamView<T>> createState() => _StreamViewState<T>();
}

class _StreamViewState<T> extends State<StreamView<T>> {
  late Stream<T> _stream = widget.stream();

  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            debugPrint('Stream error: ${snap.error}');
            return ErrorRetry(
                onRetry: () => setState(() => _stream = widget.stream()));
          }
          // null da geçerli bir değer (ör. silinmiş kayıt); yalnızca beklerken iskelet.
          if (snap.connectionState == ConnectionState.waiting ||
              snap.connectionState == ConnectionState.none) {
            return widget.loading ?? const ListSkeleton();
          }
          return FadeIn(child: widget.builder(context, snap.data as T));
        },
      );
}

// ------------------------------------------------------------------ Alt sayfalar

Future<T?> showSheet<T>(BuildContext context,
    {required String title, required Widget Function(BuildContext) builder}) {
  final c = context.c;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.background,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: c.textTertiary.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 18),
              Text(title, style: txt(21, 800, c.textPrimary, spacing: -0.4)),
              const SizedBox(height: 16),
              builder(sheet),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<bool> confirm(BuildContext context,
    {required String title,
    required String message,
    required String action,
    bool danger = true}) async {
  final ok = await showSheet<bool>(context,
      title: title,
      builder: (s) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(message,
                  style: txt(15, 500, s.c.textSecondary, height: 1.5)),
              const SizedBox(height: 24),
              AppButton(action,
                  kind: danger ? ButtonKind.danger : ButtonKind.primary,
                  onPressed: () => Navigator.pop(s, true)),
              const SizedBox(height: 10),
              AppButton(s.t('Vazgeç', 'Cancel'),
                  kind: ButtonKind.outline,
                  onPressed: () => Navigator.pop(s, false)),
            ],
          ));
  return ok ?? false;
}
