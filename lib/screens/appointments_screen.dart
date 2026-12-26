import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/appointment_model.dart';
import '../providers/session.dart';
import '../services/appointment_service.dart';
import '../ui/appointment_widgets.dart';
import '../ui/kit.dart';
import 'calendar_screen.dart';
import 'discover_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  String _filter = 'upcoming';

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final all = session.appointments;
    final pending = (all ?? [])
        .where((a) => a.status == AppointmentStatus.pending && !a.isPast)
        .toList();
    return AppPage(
      maxWidth: 720,
      title: context.t('Randevular', 'Bookings'),
      actions: [
        IconButton(
            tooltip: context.t('Takvim', 'Calendar'),
            onPressed: () => context.push(const CalendarScreen()),
            icon: const Icon(Icons.calendar_month_outlined)),
      ],
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Segmented(
              options: {
                'upcoming': context.t('Yaklaşan', 'Upcoming'),
                'pending': pending.isEmpty
                    ? context.t('Bekleyen', 'Pending')
                    : context.t('Bekleyen (${pending.length})',
                        'Pending (${pending.length})'),
                'past': context.t('Geçmiş', 'Past'),
              },
              value: _filter,
              onChanged: (v) => setState(() => _filter = v)),
        ),
        Expanded(
          child: session.loadFailed && all == null
              ? ErrorRetry(onRetry: session.retry)
              : all == null
                  ? const ListSkeleton(kind: SkeletonKind.appointment)
                  : _list(context, session, all, pending),
        ),
      ]),
    );
  }

  Widget _list(BuildContext context, Session session,
      List<AppointmentModel> all, List<AppointmentModel> pending) {
    final items = switch (_filter) {
      'pending' => pending,
      'past' => all.reversed
          .where((a) =>
              a.isPast ||
              (a.status != AppointmentStatus.pending &&
                  a.status != AppointmentStatus.accepted))
          .toList(),
      _ => all
          .where((a) => a.status == AppointmentStatus.accepted && !a.isPast)
          .toList(),
    };
    if (items.isEmpty) {
      return switch (_filter) {
        'pending' => EmptyView(
            icon: Icons.inbox_outlined,
            title: context.t('Bekleyen talep yok', 'No pending requests'),
            message: context.t('Gönderdiğin ve aldığın talepler burada durur.',
                'Requests you send and receive show up here.')),
        'past' => EmptyView(
            icon: Icons.history_rounded,
            title: context.t('Geçmiş randevun yok', 'No past appointments'),
            message: context.t('Biten ve iptal edilen randevular burada listelenir.',
                'Finished and cancelled appointments are listed here.')),
        _ => EmptyView(
            icon: Icons.event_available_outlined,
            title: context.t('Yaklaşan randevun yok', 'No upcoming appointments'),
            message: context.t('Onaylanan randevular burada görünür.',
                'Confirmed appointments show up here.'),
            action: context.t('Randevu al', 'Book now'),
            onAction: () => context.push(const DiscoverScreen())),
      };
    }
    final children = <Widget>[];
    String? day;
    for (final a in items) {
      if (dateKey(a.dateTime) != day) {
        day = dateKey(a.dateTime);
        children.add(Padding(
          padding: EdgeInsets.only(top: children.isEmpty ? 8 : 18, bottom: 10),
          child: Text(fmtRelativeDay(context, a.dateTime),
              style: txt(14.5, 700, context.c.textSecondary)),
        ));
      }
      final request = a.status == AppointmentStatus.pending &&
          !a.isPast &&
          a.receiverId == session.me.id;
      children.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: request
            ? RequestCard(a, key: ValueKey(a.id))
            : AppointmentTile(a, key: ValueKey(a.id)),
      ));
    }
    return ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), children: children);
  }
}
