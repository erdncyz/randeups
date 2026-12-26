import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/appointment_model.dart';
import '../providers/session.dart';
import '../ui/appointment_widgets.dart';
import '../ui/kit.dart';
import 'chat_screen.dart';
import 'create_appointment_screen.dart';
import 'profile_screen.dart';
import '../ui/people.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final String id;
  final bool justCreated;
  const AppointmentDetailScreen(
      {super.key, required this.id, this.justCreated = false});

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  String? _busy;

  Future<void> _run(String id, Future<void> Function() action, String done,
      {bool close = false}) async {
    setState(() => _busy = id);
    try {
      await action();
      if (!mounted) return;
      context.toast(done);
      if (close) Navigator.pop(context);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _openMap(String place) async {
    final uri = Uri.https(
        'www.google.com', '/maps/search/', {'api': '1', 'query': place});
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      context.toast(context.t('Harita açılamadı.', "Couldn't open maps."),
          error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    return AppPage(
      title: context.t('Randevu', 'Appointment'),
      body: StreamView<AppointmentModel?>(
        loading: const ListSkeleton(kind: SkeletonKind.detail),
        stream: () => session.appointmentService.watchOne(widget.id),
        builder: (context, a) => a == null
            ? EmptyView(
                icon: Icons.event_busy_rounded,
                title: context.t('Randevu bulunamadı', 'Appointment not found'),
                message: context.t(
                    'Silinmiş olabilir.', 'It may have been deleted.'))
            : _content(context, session, a),
      ),
    );
  }

  Widget _content(BuildContext context, Session session, AppointmentModel a) {
    final c = context.c;
    final service = session.appointmentService;
    final incoming = a.receiverId == session.me.id;
    final otherId = otherParty(session, a);
    final other = session.person(otherId);
    final open = a.status == AppointmentStatus.pending ||
        a.status == AppointmentStatus.accepted;

    Widget info(IconData icon, String text, {VoidCallback? onTap}) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            child: Row(children: [
              IconChip(icon, color: c.link, size: 34),
              const SizedBox(width: 14),
              Expanded(
                  child: Text(text,
                      style: txt(
                          15, 600, onTap == null ? c.textPrimary : c.link))),
            ]),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        if (widget.justCreated && open) ...[
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.wash(c.success)),
                child: Icon(
                    a.status == AppointmentStatus.accepted
                        ? Icons.check_rounded
                        : Icons.send_rounded,
                    size: 36,
                    color: c.success),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
              a.status == AppointmentStatus.accepted
                  ? context.t(
                      'Randevun onaylandı.', 'Your appointment is confirmed.')
                  : context.t(
                      'Talebin gönderildi. Yanıt gelince bildirim alırsın.',
                      "Request sent. We'll notify you when they reply."),
              textAlign: TextAlign.center,
              style: txt(16, 700, c.textPrimary)),
          const SizedBox(height: 20),
        ],
        HeroPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _HeroStatus(a),
            const SizedBox(height: 16),
            Text(a.title,
                style: txt(26, 800, Colors.white, spacing: -0.8, height: 1.2)),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fmtDay(context, a.dateTime),
                          style: txt(14.5, 600, OnHero.soft)),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                            '${fmtTime(context, a.dateTime)} – ${fmtTime(context, a.endTime)}',
                            style: txt(30, 800, Colors.white, spacing: -1.2)),
                      ),
                    ]),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Text(fmtDuration(context, a.duration),
                    style: txt(15, 700, OnHero.mint)),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        if (a.price != null ||
            a.location.isNotEmpty ||
            a.description.isNotEmpty) ...[
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (a.price != null)
                info(Icons.payments_outlined, fmtPrice(context, a.price!)),
              if (a.location.isNotEmpty)
                info(Icons.place_outlined, a.location,
                    onTap: () => _openMap(a.location)),
              if (a.description.isNotEmpty)
                info(Icons.notes_rounded, a.description),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        AppCard(
          onTap: other == null
              ? null
              : () => context.push(ProfileScreen(userId: otherId)),
          child: Row(children: [
            Avatar(other, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(personName(context, otherId),
                        style: txt(16, 700, c.textPrimary)),
                    Text(
                        incoming
                            ? context.t('Randevuyu isteyen', 'Requested by')
                            : context.t('Randevu alınan', 'Booked with'),
                        style: txt(13.5, 500, c.textSecondary)),
                  ]),
            ),
            if (!session.isGone(otherId))
              RoundIcon(Icons.chat_bubble_outline_rounded,
                  tooltip: context.t('Mesaj gönder', 'Send message'),
                  onTap: () => context.push(ChatScreen(userId: otherId))),
          ]),
        ),
        const SizedBox(height: 24),
        if (incoming && a.status == AppointmentStatus.pending && !a.isPast) ...[
          AppButton(context.t('Onayla', 'Confirm'),
              loading: _busy == 'accept',
              onPressed: _busy != null
                  ? null
                  : () => _run(
                      'accept',
                      () => service.acceptAppointment(a),
                      context.t(
                          'Randevu onaylandı.', 'Appointment confirmed.'))),
          const SizedBox(height: 10),
          AppButton(context.t('Reddet', 'Decline'),
              kind: ButtonKind.danger,
              loading: _busy == 'reject',
              onPressed: _busy != null
                  ? null
                  : () => _run('reject', () => service.rejectAppointment(a),
                      context.t('Talep reddedildi.', 'Request declined.'))),
        ] else if (open && !a.isPast)
          AppButton(
              a.status == AppointmentStatus.pending
                  ? context.t('Talebi geri çek', 'Withdraw request')
                  : context.t('Randevuyu iptal et', 'Cancel appointment'),
              kind: ButtonKind.danger,
              loading: _busy == 'cancel', onPressed: () async {
            final ok = await confirm(context,
                title: context.t(
                    'Randevu iptal edilsin mi?', 'Cancel this appointment?'),
                message: context.t(
                    '${other?.displayName ?? 'Karşı taraf'} bilgilendirilecek.',
                    '${other?.displayName ?? 'The other person'} will be notified.'),
                action: context.t('Randevuyu iptal et', 'Cancel appointment'));
            if (ok && context.mounted) {
              _run('cancel', () => service.cancelAppointment(a),
                  context.t('Randevu iptal edildi.', 'Appointment cancelled.'));
            }
          }),
        if (incoming && a.status == AppointmentStatus.accepted && a.isPast)
          AppButton(context.t('Tamamlandı işaretle', 'Mark as completed'),
              loading: _busy == 'done',
              onPressed: () => _run(
                  'done',
                  () => service.completeAppointment(a),
                  context.t('Tamamlandı.', 'Marked as completed.'))),
        if (!incoming && other != null && (!open || a.isPast)) ...[
          AppButton(context.t('Tekrar randevu al', 'Book again'),
              onPressed: () =>
                  context.push(CreateAppointmentScreen(host: other))),
          const SizedBox(height: 10),
        ],
        if (!open || a.isPast) ...[
          const SizedBox(height: 10),
          AppButton(context.t('Listemden kaldır', 'Remove from my list'),
              kind: ButtonKind.outline,
              loading: _busy == 'delete',
              onPressed: () => _run(
                  'delete',
                  () => service.deleteAppointment(a),
                  context.t('Listenden kaldırıldı.', 'Removed from your list.'),
                  close: true)),
        ],
      ],
    );
  }
}

/// Durum, koyu çam zeminde okunacak tonlarla.
class _HeroStatus extends StatelessWidget {
  final AppointmentModel appointment;
  const _HeroStatus(this.appointment);

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final (text, _, icon) = statusOf(context, a);
    final live = !a.isPast;
    final color = switch (a.status) {
      AppointmentStatus.accepted when live => OnHero.mint,
      AppointmentStatus.pending when live => OnHero.apricot,
      AppointmentStatus.rejected ||
      AppointmentStatus.cancelled =>
        const Color(0xFFFFB3B0),
      _ => OnHero.soft,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: OnHero.bottom),
        const SizedBox(width: 6),
        Text(text, style: txt(13, 800, OnHero.bottom)),
      ]),
    );
  }
}
