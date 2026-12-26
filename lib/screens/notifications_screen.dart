import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/notification_model.dart';
import '../providers/session.dart';
import '../ui/kit.dart';
import '../ui/people.dart';
import 'appointment_detail_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

/// Bildirimi okundu sayıp ilgili ekranı açar.
void openNotification(BuildContext context, NotificationModel n) {
  if (!n.isRead) {
    context
        .read<Session>()
        .notificationService
        .markAsRead(n.id)
        .catchError((_) {});
  }
  final sender = n.senderId;
  if (n.appointmentId != null) {
    context.push(AppointmentDetailScreen(id: n.appointmentId!));
  } else if (n.type == NotificationType.newMessage && sender != null) {
    context.push(ChatScreen(userId: sender));
  } else if (sender != null) {
    context.push(ProfileScreen(userId: sender));
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _group(BuildContext context, DateTime d) {
    final now = DateTime.now();
    final days = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(d.year, d.month, d.day))
        .inDays;
    if (days <= 0) return context.t('Bugün', 'Today');
    if (days == 1) return context.t('Dün', 'Yesterday');
    if (days < 7) return context.t('Bu hafta', 'This week');
    return context.t('Daha önce', 'Earlier');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final session = context.watch<Session>();
    final service = session.notificationService;
    final requests = session.me.followRequests;
    final all = session.notifications;
    // İstekler yukarıda düğmeleriyle duruyor; aynısını listede tekrarlama.
    final items = (all ?? const <NotificationModel>[])
        .where((n) =>
            n.type != NotificationType.followRequest ||
            !requests.contains(n.senderId))
        .toList();
    final unread = session.unreadNotifications;

    Future<void> run(Future<void> Function() f) async {
      try {
        await f();
      } catch (e) {
        if (context.mounted) context.toastError(e);
      }
    }

    Future<void> clear() async {
      final ok = await confirm(context,
          title: context.t(
              'Tüm bildirimler silinsin mi?', 'Delete all notifications?'),
          message: context.t('Randevuların ve mesajların etkilenmez.',
              "Your appointments and messages aren't affected."),
          action: context.t('Tümünü sil', 'Delete all'));
      if (ok) run(service.deleteAllNotifications);
    }

    final children = <Widget>[];
    if (requests.isNotEmpty) {
      children
          .add(SectionTitle(context.t('Takip istekleri', 'Follow requests')));
      children.addAll([
        for (final id in requests) _FollowRequest(id: id, key: ValueKey(id))
      ]);
    }
    String? group;
    for (final n in items) {
      final g = _group(context, n.timestamp);
      if (g != group) {
        group = g;
        children.add(SectionTitle(g));
      }
      children.add(Padding(
        key: ValueKey(n.id),
        padding: const EdgeInsets.only(bottom: 8),
        child: Dismissible(
          key: ValueKey(n.id),
          direction: DismissDirection.endToStart,
          background: Container(
              decoration: BoxDecoration(
                  color: c.wash(c.error),
                  borderRadius: BorderRadius.circular(22)),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: Icon(Icons.delete_outline_rounded, color: c.error)),
          onDismissed: (_) => run(() => service.deleteNotification(n.id)),
          child: _Row(n),
        ),
      ));
    }

    return AppPage(
      title: context.t('Bildirimler', 'Notifications'),
      actions: [
        if (unread > 0)
          IconButton(
              tooltip: context.t('Tümünü okundu say', 'Mark all as read'),
              onPressed: () => run(service.markAllAsRead),
              icon: Icon(Icons.done_all_rounded, color: c.link)),
        if (items.isNotEmpty)
          IconButton(
              tooltip: context.t('Tümünü sil', 'Delete all'),
              onPressed: clear,
              icon: Icon(Icons.delete_outline_rounded, color: c.textSecondary)),
      ],
      body: all == null
          ? (session.loadFailed
              ? ErrorRetry(onRetry: session.retry)
              : const ListSkeleton())
          : children.isEmpty
              ? EmptyView(
                  icon: Icons.notifications_none_rounded,
                  title: context.t('Bildirimin yok', 'No notifications'),
                  message: context.t(
                      'Randevu yanıtları ve yeni takipçiler burada görünür.',
                      'Booking replies and new followers show up here.'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  children: children),
    );
  }
}

class _FollowRequest extends StatefulWidget {
  final String id;
  const _FollowRequest({super.key, required this.id});
  @override
  State<_FollowRequest> createState() => _FollowRequestState();
}

class _FollowRequestState extends State<_FollowRequest> {
  bool? _accepting;

  Future<void> _do(bool accept, Future<void> Function(String) f) async {
    setState(() => _accepting = accept);
    try {
      await f(widget.id);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _accepting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final session = context.watch<Session>();
    final user = session.person(widget.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(children: [
          InkWell(
            onTap: () => context.push(ProfileScreen(userId: widget.id)),
            child: Row(children: [
              Avatar(user, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(personName(context, widget.id),
                          style: txt(15.5, 700, c.textPrimary)),
                      Text(
                          context.t('Seni takip etmek istiyor',
                              'Wants to follow you'),
                          style: txt(13.5, 500, c.textSecondary)),
                    ]),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
                child: AppButton(context.t('Sil', 'Delete'),
                    kind: ButtonKind.outline,
                    compact: true,
                    loading: _accepting == false,
                    onPressed: _accepting != null
                        ? null
                        : () => _do(false, session.auth.rejectFollowRequest))),
            const SizedBox(width: 10),
            Expanded(
                child: AppButton(context.t('Kabul et', 'Accept'),
                    compact: true,
                    loading: _accepting == true,
                    onPressed: _accepting != null
                        ? null
                        : () => _do(true, session.auth.acceptFollowRequest))),
          ]),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final NotificationModel n;
  const _Row(this.n);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final session = context.watch<Session>();
    final (title, message) = notificationText(n, english: context.english);
    final (icon, color) = notificationLook(n.type, c);
    final sender = n.senderId;
    return AppCard(
      color: n.isRead ? Colors.transparent : null,
      outlined: !n.isRead,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      onTap: () => openNotification(context, n),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (sender == null)
          IconChip(icon, color: color, size: 46)
        else
          // Kimden geldiği yüzden, ne olduğu köşedeki rozetten okunur.
          SizedBox(
            width: 54,
            height: 52,
            child: Stack(children: [
              Avatar(session.person(sender), size: 46),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 23,
                  height: 23,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(
                          color: n.isRead ? c.background : c.surface,
                          width: 2)),
                  child: Icon(icon,
                      size: 12, color: c.isDark ? c.background : Colors.white),
                ),
              ),
            ]),
          ),
        const SizedBox(width: 13),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(title,
                      style: txt(15, n.isRead ? 700 : 800, c.textPrimary))),
              const SizedBox(width: 8),
              Text(fmtAgo(context, n.timestamp),
                  style: txt(12.5, 600, n.isRead ? c.textTertiary : c.link)),
              if (!n.isRead) ...[
                const SizedBox(width: 7),
                Semantics(
                  label: context.t('Okunmadı', 'Unread'),
                  child: Container(
                      width: 8,
                      height: 8,
                      decoration:
                          BoxDecoration(color: c.link, shape: BoxShape.circle)),
                ),
              ],
            ]),
            const SizedBox(height: 3),
            Text(message, style: txt(14, 500, c.textSecondary)),
          ]),
        ),
      ]),
    );
  }
}
