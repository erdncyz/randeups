import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/appointment_model.dart';
import '../providers/session.dart';
import '../screens/appointment_detail_screen.dart';
import 'kit.dart';
import 'people.dart';

(String, Color, IconData) statusOf(BuildContext context, AppointmentModel a) {
  final c = context.c;
  return switch (a.status) {
    AppointmentStatus.pending ||
    AppointmentStatus.followRequestRequired =>
      a.isPast
          ? (
              context.t('Yanıtlanmadı', 'Unanswered'),
              c.textSecondary,
              Icons.schedule_rounded
            )
          : (
              context.t('Onay bekliyor', 'Pending'),
              c.warning,
              Icons.schedule_rounded
            ),
    AppointmentStatus.accepted => a.isPast
        ? (context.t('Geçti', 'Past'), c.textSecondary, Icons.history_rounded)
        : (context.t('Onaylandı', 'Confirmed'), c.success, Icons.check_rounded),
    AppointmentStatus.rejected => (
        context.t('Reddedildi', 'Declined'),
        c.error,
        Icons.close_rounded
      ),
    AppointmentStatus.cancelled => (
        context.t('İptal edildi', 'Cancelled'),
        c.error,
        Icons.block_rounded
      ),
    AppointmentStatus.completed => (
        context.t('Tamamlandı', 'Completed'),
        c.businessTone,
        Icons.done_all_rounded
      ),
  };
}

class StatusPill extends StatelessWidget {
  final AppointmentModel appointment;
  const StatusPill(this.appointment, {super.key});

  @override
  Widget build(BuildContext context) {
    final (text, color, icon) = statusOf(context, appointment);
    return Pill(text, color: color, icon: icon);
  }
}

String otherParty(Session s, AppointmentModel a) =>
    a.senderId == s.me.id ? a.receiverId : a.senderId;

class AppointmentTile extends StatelessWidget {
  final AppointmentModel appointment;
  final bool showDate;
  const AppointmentTile(this.appointment, {super.key, this.showDate = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final a = appointment;
    final session = context.watch<Session>();
    final other = session.person(otherParty(session, a));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => context.push(AppointmentDetailScreen(id: a.id)),
      child: Row(children: [
        SizedBox(
          width: 54,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(fmtTime(context, a.dateTime),
                style: txt(17, 800, c.textPrimary, spacing: -0.4)),
            const SizedBox(height: 2),
            Text(
                showDate
                    ? fmtShort(context, a.dateTime)
                    : fmtDuration(context, a.duration),
                style: txt(12, 600, c.textSecondary)),
          ]),
        ),
        Container(
            width: 1,
            height: 44,
            margin: const EdgeInsets.only(right: 14, left: 4),
            color: c.border),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: txt(15.5, 700, c.textPrimary)),
            const SizedBox(height: 6),
            Row(children: [
              Avatar(other, size: 20),
              const SizedBox(width: 7),
              Expanded(
                child: Text(personName(context, otherParty(session, a)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: txt(13.5, 500, c.textSecondary)),
              ),
            ]),
          ]),
        ),
        const SizedBox(width: 10),
        StatusPill(a),
      ]),
    );
  }
}

/// Bana gelen, yanıt bekleyen talep: burada yanıtlanabilir.
class RequestCard extends StatefulWidget {
  final AppointmentModel appointment;
  const RequestCard(this.appointment, {super.key});

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  bool? _answer;

  Future<void> _respond(bool accept) async {
    final service = context.read<Session>().appointmentService;
    setState(() => _answer = accept);
    try {
      accept
          ? await service.acceptAppointment(widget.appointment)
          : await service.rejectAppointment(widget.appointment);
      if (mounted) {
        context.toast(accept
            ? context.t('Randevu onaylandı.', 'Appointment confirmed.')
            : context.t('Talep reddedildi.', 'Request declined.'));
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _answer = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final a = widget.appointment;
    final sender = context.watch<Session>().person(a.senderId);
    return AppCard(
      onTap: () => context.push(AppointmentDetailScreen(id: a.id)),
      child: Column(children: [
        Row(children: [
          Avatar(sender, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(personName(context, a.senderId),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(15.5, 700, c.textPrimary)),
              const SizedBox(height: 2),
              Text(
                  '${a.title}, ${fmtRelativeDay(context, a.dateTime)} ${fmtTime(context, a.dateTime)}',
                  maxLines: 2,
                  style: txt(13.5, 500, c.textSecondary)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: AppButton(context.t('Reddet', 'Decline'),
                  compact: true,
                  kind: ButtonKind.outline,
                  loading: _answer == false,
                  onPressed: _answer != null ? null : () => _respond(false))),
          const SizedBox(width: 10),
          Expanded(
              child: AppButton(context.t('Onayla', 'Confirm'),
                  compact: true,
                  loading: _answer == true,
                  onPressed: _answer != null ? null : () => _respond(true))),
        ]),
      ]),
    );
  }
}
