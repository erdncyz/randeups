import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../services/appointment_service.dart' show atTime, timeKey;
import '../ui/kit.dart';

/// Müsaitlik: hangi günler, hangi saatler, hangi kurallar.
class AppointmentSettingsScreen extends StatefulWidget {
  const AppointmentSettingsScreen({super.key});

  @override
  State<AppointmentSettingsScreen> createState() =>
      _AppointmentSettingsScreenState();
}

class _AppointmentSettingsScreenState extends State<AppointmentSettingsScreen> {
  late final _me = context.read<Session>().me;
  late final Set<int> _days = {..._me.availableDays};
  late String _start = _me.availableHours['start'] ?? '09:00';
  late String _end = _me.availableHours['end'] ?? '18:00';
  late bool _auto = _me.autoAcceptAppointments;
  late int _limit = _me.maxAppointmentsPerDay;
  late int _notice = _me.minNoticeHours;
  bool _busy = false;

  Future<void> _pick(bool start) async {
    final current = atTime(DateTime.now(), start ? _start : _end);
    final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(current),
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!));
    if (t == null) return;
    // Saatler yarım saatlik dilimlere oturur.
    final minute = t.minute < 15
        ? 0
        : t.minute < 45
            ? 30
            : 60;
    final total = (t.hour * 60 + minute).clamp(0, 23 * 60 + 30);
    final value = timeKey(DateTime(2000, 1, 1, total ~/ 60, total % 60));
    setState(() => start ? _start = value : _end = value);
  }

  Future<void> _save() async {
    if (_days.isEmpty) {
      context.toast(
          context.t('En az bir gün seç.', 'Choose at least one day.'),
          error: true);
      return;
    }
    if (_start.compareTo(_end) >= 0) {
      context.toast(
          context.t('Kapanış saati açılıştan sonra olmalı.',
              'Closing time must be after opening time.'),
          error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<Session>().auth.updateAppointmentSettings({
        'availableDays': _days.toList()..sort(),
        'availableHours': {'start': _start, 'end': _end},
        'autoAcceptAppointments': _auto,
        'maxAppointmentsPerDay': _limit,
        'minNoticeHours': _notice,
        'configured': true,
      });
      if (!mounted) return;
      context.toast(context.t('Müsaitliğin kaydedildi.', 'Availability saved.'));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        context.toastError(e);
        setState(() => _busy = false);
      }
    }
  }

  String _noticeLabel(int h) => h == 0
      ? context.t('Yok', 'None')
      : h % 24 == 0
          ? context.t('${h ~/ 24} gün', h == 24 ? '1 day' : '${h ~/ 24} days')
          : context.t('$h saat', h == 1 ? '1 hour' : '$h hours');

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget time(String label, String value, bool start) => Expanded(
          child: AppCard(
            onTap: () => _pick(start),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: txt(13, 600, c.textSecondary)),
                  const SizedBox(height: 2),
                  Text(value, style: txt(24, 800, c.textPrimary, spacing: -0.5)),
                ]),
          ),
        );
    return AppPage(
      title: context.t('Müsaitlik', 'Availability'),
      bottom: AppButton(context.t('Kaydet', 'Save'),
          loading: _busy, onPressed: _save),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SectionTitle(context.t('Açık günler', 'Open days')),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var d = 1; d <= 7; d++)
              PickChip(weekdayShort(context)[d - 1],
                  selected: _days.contains(d),
                  onTap: () => setState(() =>
                      _days.contains(d) ? _days.remove(d) : _days.add(d))),
          ]),
          SectionTitle(context.t('Saatler', 'Hours')),
          Row(children: [
            time(context.t('Açılış', 'Opens'), _start, true),
            const SizedBox(width: 12),
            time(context.t('Kapanış', 'Closes'), _end, false),
          ]),
          SectionTitle(context.t('Kurallar', 'Rules')),
          TileGroup(children: [
            SwitchTile(
                title: context.t('Otomatik onayla', 'Confirm automatically'),
                subtitle: context.t('Boş saate gelen talepler beklemeden onaylanır.',
                    'Requests for open times are confirmed right away.'),
                value: _auto,
                onChanged: (v) => setState(() => _auto = v)),
            AppTile(
                title: context.t('Günlük en fazla randevu', 'Daily limit'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      tooltip: context.t('Azalt', 'Decrease'),
                      onPressed:
                          _limit > 1 ? () => setState(() => _limit--) : null,
                      icon: const Icon(Icons.remove_circle_outline_rounded)),
                  SizedBox(
                      width: 28,
                      child: Text('$_limit',
                          textAlign: TextAlign.center,
                          style: txt(17, 800, c.textPrimary))),
                  IconButton(
                      tooltip: context.t('Artır', 'Increase'),
                      onPressed:
                          _limit < 50 ? () => setState(() => _limit++) : null,
                      icon: const Icon(Icons.add_circle_outline_rounded)),
                ])),
          ]),
          SectionTitle(context.t('En az ne kadar önceden alınabilir?',
              'Minimum notice')),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final h in {0, 1, 2, 6, 12, 24, 48, _notice}.toList()..sort())
              PickChip(_noticeLabel(h),
                  selected: h == _notice,
                  onTap: () => setState(() => _notice = h)),
          ]),
          const SizedBox(height: 20),
          Text(
              context.t(
                  'Tek bir günü veya saati kapatmak için takvimi kullan.',
                  'To close a single day or time, use the calendar.'),
              style: txt(14, 500, c.textSecondary)),
        ],
      ),
    );
  }
}
