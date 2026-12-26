import 'dart:async';

import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import 'kit.dart';

OverlayEntry? _current;

/// Kısa bildirim. Yapılan işin sonucu altta, menünün üstünde belirir ki geri
/// tuşu, sekmeler ve alt düğmeler açık kalsın; dışarıdan gelen haber
/// ([fromTop]) üstten iner. Dokununca ya da geldiği yöne kaydırınca gider.
void showToast(
  OverlayState overlay, {
  String? title,
  required String message,
  required IconData icon,
  required Color Function(AppColors) color,
  VoidCallback? onTap,
  bool fromTop = false,
  Duration stay = const Duration(milliseconds: 3200),
}) {
  _current?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      title: title,
      message: message,
      icon: icon,
      color: color,
      onTap: onTap,
      fromTop: fromTop,
      stay: stay,
      onGone: () {
        if (_current != entry) return;
        _current = null;
        entry.remove();
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  final String? title;
  final String message;
  final IconData icon;
  final Color Function(AppColors) color;
  final VoidCallback? onTap;
  final bool fromTop;
  final Duration stay;
  final VoidCallback onGone;
  const _Toast(
      {this.title,
      required this.message,
      required this.icon,
      required this.color,
      this.onTap,
      required this.fromTop,
      required this.stay,
      required this.onGone});

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      reverseDuration: const Duration(milliseconds: 220));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.stay, _close);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    _timer?.cancel();
    await _controller.reverse();
    if (mounted) widget.onGone();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final wide = context.isWide;
    final color = widget.color(c);
    // Geniş ekranda köşe boş; hepsi orada görünür.
    final top = wide || widget.fromTop;
    final curve = CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn);
    return Positioned(
      top: top ? 0 : null,
      bottom: top ? null : MediaQuery.viewInsetsOf(context).bottom,
      left: 0,
      right: 0,
      child: SafeArea(
        top: top,
        bottom: !top,
        child: Align(
          alignment: wide
              ? Alignment.topRight
              : top
                  ? Alignment.topCenter
                  : Alignment.bottomCenter,
          heightFactor: 1,
          child: Padding(
            padding: wide
                ? const EdgeInsets.fromLTRB(14, 20, 24, 24)
                : EdgeInsets.fromLTRB(14, 8, 14, top ? 24 : 92),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: AnimatedBuilder(
                animation: curve,
                builder: (_, child) => Opacity(
                  opacity: _controller.value,
                  child: Transform.translate(
                      offset: Offset(0, (1 - curve.value) * (top ? -56 : 40)), child: child),
                ),
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  child: GestureDetector(
                    onVerticalDragEnd: (d) {
                      final v = d.primaryVelocity ?? 0;
                      if (top ? v < 0 : v > 0) _close();
                    },
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(
                                  alpha: context.isDark ? 0.5 : 0.16),
                              blurRadius: 32,
                              offset: const Offset(0, 12)),
                        ],
                      ),
                      child: Material(
                        color: c.isDark ? c.surfaceVariant : c.surface,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                            side: BorderSide(color: c.border)),
                        child: InkWell(
                          onTap: () {
                            widget.onTap?.call();
                            _close();
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                            child: Row(children: [
                              IconChip(widget.icon, color: color, size: 40),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (widget.title != null)
                                        Text(widget.title!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                txt(14.5, 800, c.textPrimary)),
                                      Text(widget.message,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: txt(
                                              14,
                                              widget.title == null ? 700 : 500,
                                              widget.title == null
                                                  ? c.textPrimary
                                                  : c.textSecondary)),
                                    ]),
                              ),
                              if (widget.onTap != null) ...[
                                const SizedBox(width: 8),
                                Icon(Icons.chevron_right_rounded,
                                    color: c.textTertiary),
                              ],
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bildirim türünün ikonu ve rengi; liste ve anlık bildirim aynı dili kullanır.
(IconData, Color) notificationLook(NotificationType type, AppColors c) =>
    switch (type) {
      NotificationType.appointmentRequest => (
          Icons.event_note_rounded,
          c.accent
        ),
      NotificationType.appointmentAccepted => (
          Icons.event_available_rounded,
          c.success
        ),
      NotificationType.appointmentRejected ||
      NotificationType.appointmentCancelled =>
        (Icons.event_busy_rounded, c.error),
      NotificationType.appointmentReminder => (Icons.alarm_rounded, c.warning),
      NotificationType.newMessage => (
          Icons.chat_bubble_rounded,
          c.businessTone
        ),
      NotificationType.newFollower ||
      NotificationType.followRequest ||
      NotificationType.followAccepted =>
        (Icons.person_add_alt_1_rounded, c.link),
      NotificationType.system => (Icons.info_rounded, c.businessTone),
    };

(String, String) notificationText(NotificationModel n,
    {required bool english}) {
  final actor = n.data?['actorName']?.toString();
  return actor == null
      ? (n.title, n.message)
      : NotificationService.textFor(
          n.type, actor, n.data?['detail']?.toString(),
          english: english);
}
