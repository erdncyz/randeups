import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/appointment_model.dart';
import '../providers/session.dart';
import '../services/appointment_service.dart';
import '../ui/appointment_widgets.dart';
import '../ui/kit.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _day = DateTime.now();
  DateTime _focused = DateTime.now();
  bool _saving = false;

  Future<void> _toggleDay(Session session, bool closed) async {
    final dates = [...session.me.blockedDates];
    closed ? dates.add(dateKey(_day)) : dates.remove(dateKey(_day));
    await _save(session, {'blockedDates': dates});
  }

  Future<void> _save(Session session, Map<String, dynamic> settings) async {
    setState(() => _saving = true);
    try {
      await session.auth.updateAppointmentSettings(settings);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _editHours(Session session) {
    showSheet<void>(context,
        title: context.t('Kapalı saatler', 'Blocked times'),
        builder: (sheet) => _HoursEditor(
            day: _day,
            session: session,
            onSave: (times) {
              Navigator.pop(sheet);
              final all = Map<String, List<String>>.from(
                  session.me.blockedTimeSlots);
              times.isEmpty
                  ? all.remove(dateKey(_day))
                  : all[dateKey(_day)] = times;
              _save(session, {'blockedTimeSlots': all});
            }));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final session = context.watch<Session>();
    final me = session.me;
    final active = (session.appointments ?? const <AppointmentModel>[])
        .where((a) =>
            a.status == AppointmentStatus.accepted ||
            a.status == AppointmentStatus.completed ||
            (a.status == AppointmentStatus.pending && !a.isPast))
        .toList();
    List<AppointmentModel> on(DateTime d) =>
        active.where((a) => dateKey(a.dateTime) == dateKey(d)).toList();
    final selected = on(_day);
    final closed = me.blockedDates.contains(dateKey(_day));
    final weeklyOff = !me.availableDays.contains(_day.weekday);
    final past = _day.isBefore(DateTime.now().subtract(const Duration(days: 1)));
    final blocked = me.blockedTimeSlots[dateKey(_day)] ?? const <String>[];

    Widget dayCell(DateTime d, {Color? bg, required Color fg, bool ring = false}) =>
        Center(
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: ring ? Border.all(color: c.link, width: 1.5) : null),
            child: Text('${d.day}',
                style: txt(15, 700, fg).copyWith(
                    decoration: me.blockedDates.contains(dateKey(d))
                        ? TextDecoration.lineThrough
                        : null)),
          ),
        );
    bool off(DateTime d) =>
        me.blockedDates.contains(dateKey(d)) ||
        !me.availableDays.contains(d.weekday);

    return AppPage(
      maxWidth: 720,
      title: context.t('Takvim', 'Calendar'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
            child: TableCalendar<AppointmentModel>(
              locale: context.lang,
              firstDay: DateTime(DateTime.now().year - 2),
              lastDay: DateTime(DateTime.now().year + 2, 12, 31),
              focusedDay: _focused,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableGestures: AvailableGestures.horizontalSwipe,
              rowHeight: 48,
              daysOfWeekHeight: 28,
              selectedDayPredicate: (d) => isSameDay(d, _day),
              onDaySelected: (d, f) => setState(() {
                _day = d;
                _focused = f;
              }),
              onPageChanged: (f) => _focused = f,
              eventLoader: on,
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: txt(16, 700, c.textPrimary),
                leftChevronIcon:
                    Icon(Icons.chevron_left_rounded, color: c.textPrimary),
                rightChevronIcon:
                    Icon(Icons.chevron_right_rounded, color: c.textPrimary),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: txt(12.5, 700, c.textSecondary),
                  weekendStyle: txt(12.5, 700, c.textSecondary)),
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (_, d, __) => dayCell(d,
                    fg: off(d) ? c.textTertiary : c.textPrimary),
                outsideBuilder: (_, d, __) =>
                    dayCell(d, fg: c.textTertiary.withValues(alpha: 0.5)),
                todayBuilder: (_, d, __) =>
                    dayCell(d, fg: c.link, ring: true),
                selectedBuilder: (_, d, __) =>
                    dayCell(d, fg: Colors.white, bg: c.primary),
                markerBuilder: (_, d, events) => events.isEmpty
                    ? null
                    : Positioned(
                        bottom: 0,
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          for (final e in events.take(3))
                            Container(
                                width: 5,
                                height: 5,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        e.status == AppointmentStatus.pending
                                            ? c.warning
                                            : c.success)),
                        ])),
              ),
            ),
          ),
          SectionTitle(fmtRelativeDay(context, _day)),
          if (!past) ...[
            TileGroup(children: [
              if (weeklyOff)
                AppTile(
                    icon: Icons.event_busy_outlined,
                    title: context.t('Haftalık kapalı gün', 'Weekly day off'),
                    subtitle: context.t('Müsaitlik ayarlarından değiştirebilirsin.',
                        'Change this in availability settings.'))
              else ...[
                SwitchTile(
                    icon: Icons.event_busy_outlined,
                    title: context.t('Günü randevuya kapat', 'Close this day'),
                    value: closed,
                    onChanged: _saving
                        ? (_) {}
                        : (v) => _toggleDay(session, v)),
                if (!closed)
                  AppTile(
                      icon: Icons.more_time_rounded,
                      title: context.t('Kapalı saatler', 'Blocked times'),
                      subtitle: blocked.isEmpty
                          ? context.t('Yok', 'None')
                          : ([...blocked]..sort()).join(', '),
                      onTap: () => _editHours(session)),
              ],
            ]),
            const SizedBox(height: 14),
          ],
          if (selected.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                  context.t('Bu günde randevu yok.', 'No appointments this day.'),
                  textAlign: TextAlign.center,
                  style: txt(14.5, 500, c.textSecondary)),
            ),
          for (final a in selected)
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppointmentTile(a)),
        ],
      ),
    );
  }
}

class _HoursEditor extends StatefulWidget {
  final DateTime day;
  final Session session;
  final ValueChanged<List<String>> onSave;
  const _HoursEditor(
      {required this.day, required this.session, required this.onSave});

  @override
  State<_HoursEditor> createState() => _HoursEditorState();
}

class _HoursEditorState extends State<_HoursEditor> {
  late final Set<String> _blocked = {
    ...?widget.session.me.blockedTimeSlots[dateKey(widget.day)]
  };

  @override
  Widget build(BuildContext context) {
    final hours = widget.session.me.availableHours;
    final times = <String>[];
    final close = atTime(widget.day, hours['end'] ?? '18:00');
    for (var t = atTime(widget.day, hours['start'] ?? '09:00');
        t.isBefore(close);
        t = t.add(const Duration(minutes: 30))) {
      times.add(timeKey(t));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
          context.t('Seçtiğin yarım saatlik dilimlere randevu alınamaz.',
              "The half-hour slots you pick can't be booked."),
          style: txt(14.5, 500, context.c.textSecondary)),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final t in times)
          PickChip(t,
              selected: _blocked.contains(t),
              onTap: () => setState(() =>
                  _blocked.contains(t) ? _blocked.remove(t) : _blocked.add(t))),
      ]),
      const SizedBox(height: 24),
      AppButton(context.t('Kaydet', 'Save'),
          onPressed: () => widget.onSave(_blocked.toList()..sort())),
    ]);
  }
}
