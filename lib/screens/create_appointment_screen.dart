import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/session.dart';
import '../services/appointment_service.dart';
import '../ui/kit.dart';
import 'appointment_detail_screen.dart';

/// Randevu alma: ne, ne zaman, onayla. Yalnızca gerçekten boş saatler seçilir.
class CreateAppointmentScreen extends StatefulWidget {
  final UserModel host;
  final ServiceModel? service;
  const CreateAppointmentScreen({super.key, required this.host, this.service});

  @override
  State<CreateAppointmentScreen> createState() =>
      _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _location = TextEditingController();
  final _note = TextEditingController();
  late UserModel _host = widget.host;
  late ServiceModel? _service = widget.service ??
      (_host.services.length == 1 ? _host.services.first : null);
  int _duration = 60;
  late DateTime _day = _firstOpenDay();
  DateTime? _time;
  List<TimeSlot>? _slots;
  bool _failed = false;
  bool _busy = false;
  int _request = 0;

  bool get _byService => _host.services.isNotEmpty;
  int get _minutes =>
      _byService ? (_service?.durationMinutes ?? 30) : _duration;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  bool _isOpen(DateTime d) =>
      _host.availableDays.contains(d.weekday) &&
      !_host.blockedDates.contains(dateKey(d));

  DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

  DateTime _firstOpenDay() {
    final now = DateTime.now().add(Duration(hours: _host.minNoticeHours));
    for (var i = 0; i < 60; i++) {
      final d = _addDays(_today(), i);
      final close = atTime(d, _host.availableHours['end'] ?? '18:00');
      if (_isOpen(d) && close.isAfter(now)) return d;
    }
    return _today();
  }

  @override
  void initState() {
    super.initState();
    _location.text = _host.address;
    _loadSlots();
    _refreshHost();
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _refreshHost() async {
    try {
      final fresh =
          await context.read<Session>().auth.getUserProfile(widget.host.id);
      if (mounted) setState(() => _host = fresh);
    } catch (_) {}
  }

  Future<void> _loadSlots() async {
    final request = ++_request;
    setState(() {
      _slots = null;
      _failed = false;
    });
    try {
      final slots = await context
          .read<Session>()
          .appointmentService
          .daySlots(_host, _day, _minutes);
      if (!mounted || request != _request) return;
      setState(() {
        _slots = slots;
        if (!slots.any((s) => s.available && s.start == _time)) _time = null;
      });
    } catch (e) {
      debugPrint('Slots failed: $e');
      if (mounted && request == _request) setState(() => _failed = true);
    }
  }

  Future<void> _book() async {
    if (!_byService && !_form.currentState!.validate()) return;
    if (_byService && _service == null) {
      context.toast(
          context.t('Önce bir hizmet seç.', 'Choose a service first.'),
          error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final a =
          await context.read<Session>().appointmentService.createAppointment(
                receiverId: _host.id,
                title: _byService ? _service!.name : _title.text.trim(),
                dateTime: _time!,
                durationMinutes: _minutes,
                location: _location.text.trim(),
                description: _note.text.trim(),
                price: _byService ? _service!.price : null,
              );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          pageRoute(AppointmentDetailScreen(id: a.id, justCreated: true)));
    } catch (e) {
      if (mounted) {
        context.toastError(e);
        setState(() => _busy = false);
        _loadSlots();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final me = context.watch<Session>().me;
    final blocker = bookingBlocker(me, _host);
    if (blocker != null) {
      return AppPage(
        title: context.t('Randevu al', 'Book'),
        body: EmptyView(
            icon: Icons.lock_outline_rounded,
            title: _host.displayName,
            message: context.t(blocker.tr, blocker.en),
            action: context.t('Geri dön', 'Go back'),
            onAction: () => Navigator.pop(context)),
      );
    }
    return AppPage(
      title: context.t('Randevu al', 'Book'),
      bottom: AppButton(
          _time == null
              ? context.t('Saat seç', 'Choose a time')
              : context.t(
                  '${fmtShort(context, _time!)} ${fmtTime(context, _time!)} için iste',
                  'Request ${fmtShort(context, _time!)}, ${fmtTime(context, _time!)}'),
          loading: _busy,
          onPressed: _time == null ? null : _book),
      body: Form(
        key: _form,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Row(children: [
              Avatar(_host, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_host.displayName,
                          style: txt(17, 700, c.textPrimary)),
                      Text(
                          _host.autoAcceptAppointments
                              ? context.t(
                                  'Anında onaylanır', 'Confirmed instantly')
                              : context.t('Talebin onaya gönderilir',
                                  'Your request needs approval'),
                          style: txt(13.5, 500, c.textSecondary)),
                    ]),
              ),
            ]),
            if (_byService) ...[
              SectionTitle(context.t('Hizmet', 'Service')),
              for (final s in _host.services)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child:
                      ServiceRow(s, selected: _service?.id == s.id, onTap: () {
                    setState(() => _service = s);
                    _loadSlots();
                  }),
                ),
            ] else ...[
              const SizedBox(height: 24),
              AppField(
                  controller: _title,
                  label: context.t('Konu', 'What for?'),
                  hint: context.t('Örn. Kahve, proje görüşmesi',
                      'e.g. Coffee, project call'),
                  icon: Icons.edit_outlined,
                  maxLength: 60,
                  capitalization: TextCapitalization.sentences,
                  validator: (v) => v.trim().isEmpty
                      ? context.t('Kısaca konuyu yaz.', 'Add a short topic.')
                      : null),
              const SizedBox(height: 8),
              Text(context.t('Süre', 'Duration'),
                  style: txt(13, 700, c.textSecondary)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final m in [30, 60, 90, 120])
                  PickChip(fmtDuration(context, m), selected: _duration == m,
                      onTap: () {
                    setState(() => _duration = m);
                    _loadSlots();
                  }),
              ]),
            ],
            SectionTitle(context.t('Gün', 'Day'),
                action: context.t('Takvim', 'Calendar'), onAction: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _isOpen(_day) ? _day : null,
                firstDate: _today(),
                lastDate: _addDays(_today(), 180),
                selectableDayPredicate: _isOpen,
              );
              if (picked != null) _pickDay(picked);
            }),
            _dayStrip(),
            SectionTitle(context.t('Saat', 'Time')),
            _slotGrid(),
            const SizedBox(height: 24),
            AppField(
                controller: _location,
                label: context.t('Yer (isteğe bağlı)', 'Place (optional)'),
                icon: Icons.place_outlined,
                capitalization: TextCapitalization.sentences),
            const SizedBox(height: 16),
            AppField(
                controller: _note,
                label: context.t('Not (isteğe bağlı)', 'Note (optional)'),
                maxLines: 3,
                maxLength: 300,
                capitalization: TextCapitalization.sentences),
          ],
        ),
      ),
    );
  }

  void _pickDay(DateTime d) {
    setState(() {
      _day = d;
      _time = null;
    });
    _loadSlots();
  }

  Widget _dayStrip() {
    final c = context.c;
    final days = [for (var i = 0; i < 21; i++) _addDays(_today(), i)];
    if (!days.contains(_day)) days.add(_day);
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = days[i];
          final open = _isOpen(d);
          final selected = d == _day;
          final fg = selected
              ? Colors.white
              : open
                  ? c.textPrimary
                  : c.textTertiary;
          return Semantics(
            button: true,
            selected: selected,
            enabled: open,
            label: fmtDay(context, d),
            excludeSemantics: true,
            onTap: open ? () => _pickDay(d) : null,
            child: Material(
              color: selected
                  ? c.primary
                  : open
                      ? c.surface
                      : Colors.transparent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: selected ? c.primary : c.border)),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: open ? () => _pickDay(d) : null,
                child: SizedBox(
                  width: 58,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(weekdayShort(context)[d.weekday - 1],
                            style: txt(12.5, 600,
                                selected ? Colors.white : c.textSecondary)),
                        const SizedBox(height: 2),
                        Text('${d.day}',
                            style: txt(20, 800, fg, spacing: -0.5).copyWith(
                                decoration:
                                    open ? null : TextDecoration.lineThrough)),
                      ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _slotGrid() {
    final c = context.c;
    if (_failed) return ErrorRetry(onRetry: _loadSlots);
    // Bugün çoktan geçmiş saatler yalnızca kalabalık yapar.
    final now = DateTime.now();
    final slots = _slots
        ?.where((s) => s.available || s.start.isAfter(now))
        .toList();
    if (slots == null) {
      return Shimmer(
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < 12; i++)
            const Bone(width: 76, height: 46, radius: 14),
        ]),
      );
    }
    if (!slots.any((s) => s.available)) {
      return AppCard(
        child: Text(
            context.t('Bu günde boş saat kalmadı. Başka bir gün seç.',
                'No open times left on this day. Try another day.'),
            style: txt(14.5, 500, c.textSecondary)),
      );
    }
    return LayoutBuilder(builder: (context, box) {
      final columns = (box.maxWidth / 84).floor().clamp(3, 7);
      final width = (box.maxWidth - (columns - 1) * 8) / columns;
      Widget tile(TimeSlot s) => Semantics(
            button: true,
            enabled: s.available,
            selected: s.start == _time,
            child: Material(
              color: s.start == _time
                  ? c.primary
                  : s.available
                      ? c.surface
                      : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
                side: BorderSide(
                    color: s.start == _time
                        ? c.primary
                        : s.available
                            ? c.border
                            : Colors.transparent),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap:
                    s.available ? () => setState(() => _time = s.start) : null,
                child: SizedBox(
                  width: width,
                  height: 46,
                  child: Center(
                    child: Text(fmtTime(context, s.start),
                        style: txt(
                                15,
                                s.available ? 700 : 500,
                                s.start == _time
                                    ? Colors.white
                                    : s.available
                                        ? c.textPrimary
                                        : c.textTertiary)
                            .copyWith(
                                decoration: s.available
                                    ? null
                                    : TextDecoration.lineThrough)),
                  ),
                ),
              ),
            ),
          );
      final parts = [
        (context.t('Sabah', 'Morning'), Icons.wb_twilight_rounded, 0, 12),
        (
          context.t('Öğleden sonra', 'Afternoon'),
          Icons.wb_sunny_outlined,
          12,
          17
        ),
        (context.t('Akşam', 'Evening'), Icons.nights_stay_outlined, 17, 24),
      ];
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (name, icon, from, to) in parts)
          if (slots.any((s) => s.start.hour >= from && s.start.hour < to)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 10),
              child: Row(children: [
                Icon(icon, size: 17, color: c.textSecondary),
                const SizedBox(width: 7),
                Text(name, style: txt(13.5, 700, c.textSecondary)),
              ]),
            ),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in slots)
                if (s.start.hour >= from && s.start.hour < to) tile(s),
            ]),
            const SizedBox(height: 14),
          ],
      ]);
    });
  }
}

class ServiceRow extends StatelessWidget {
  final ServiceModel service;
  final bool? selected;
  final VoidCallback? onTap;
  final Widget? trailing;
  const ServiceRow(this.service,
      {super.key, this.selected, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final on = selected ?? false;
    return Semantics(
      selected: selected,
      child: Material(
        color: on ? c.brandSoft : c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side:
                BorderSide(color: on ? c.link : c.border, width: on ? 1.8 : 1)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service.name, style: txt(15.5, 700, c.textPrimary)),
                      const SizedBox(height: 1),
                      Text(fmtDuration(context, service.durationMinutes),
                          style: txt(13.5, 500, c.textSecondary)),
                    ]),
              ),
              const SizedBox(width: 12),
              Text(fmtPrice(context, service.price),
                  style: txt(15.5, 800, c.textPrimary)),
              if (trailing != null) ...[const SizedBox(width: 6), trailing!],
            ]),
          ),
        ),
      ),
    );
  }
}
