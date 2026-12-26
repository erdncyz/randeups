import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/appointment_model.dart';
import '../models/user_model.dart';
import '../providers/session.dart';
import '../services/appointment_service.dart';
import '../ui/appointment_widgets.dart';
import '../ui/kit.dart';
import 'appointment_detail_screen.dart';
import 'appointment_settings_screen.dart';
import 'create_appointment_screen.dart';
import 'discover_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'services_screen.dart';
import 'shell_screen.dart';
import '../ui/people.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final c = context.c;
    final me = session.me;
    final now = DateTime.now();
    final all = session.appointments;
    final accepted = (all ?? const <AppointmentModel>[])
        .where((a) => a.status == AppointmentStatus.accepted)
        .toList();
    final today =
        accepted.where((a) => dateKey(a.dateTime) == dateKey(now)).toList();
    final upcoming = accepted.where((a) => !a.isPast).toList();
    final requests = session.incomingRequests;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        bottom: false,
        child: Capped(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              Row(children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(fmtDay(context, now),
                            style: txt(14, 600, c.textSecondary)),
                        Text(
                            me.isBusiness
                                ? me.displayName
                                : context.t(
                                    'Merhaba ${me.displayName.split(' ').first}',
                                    'Hi ${me.displayName.split(' ').first}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: txt(29, 800, c.textPrimary, spacing: -1)),
                      ]),
                ),
                if (me.isBusiness) ...[
                  RoundIcon(Icons.search_rounded,
                      tooltip: context.t('Keşfet', 'Discover'),
                      onTap: () => context.push(const DiscoverScreen())),
                  const SizedBox(width: 8),
                ],
                RoundIcon(Icons.notifications_none_rounded,
                    tooltip: context.t('Bildirimler', 'Notifications'),
                    badge: session.unreadNotifications,
                    onTap: () => context.push(const NotificationsScreen())),
              ]),
              const SizedBox(height: 20),
              if (session.auth.isPasswordAccount &&
                  !(session.auth.currentUser?.emailVerified ?? true))
                const _VerifyBanner(),
              if (session.loadFailed && all == null)
                ErrorRetry(onRetry: session.retry)
              else if (all == null)
                const ListSkeleton(
                    kind: SkeletonKind.home, padding: EdgeInsets.zero)
              else ...[
                if (me.isBusiness)
                  _BusinessSummary(
                      today: today, upcoming: upcoming, requests: requests)
                else
                  _NextAppointment(upcoming.firstOrNull),
                if (me.isBusiness) _SetupSteps(me),
                if (requests.isNotEmpty) ...[
                  SectionTitle(
                      context.t('Yanıt bekleyenler', 'Waiting for you')),
                  for (final a in requests.take(5))
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: RequestCard(a, key: ValueKey(a.id))),
                ],
                if (me.isBusiness) ...[
                  SectionTitle(context.t('Bugünün akışı', "Today's schedule")),
                  if (today.isEmpty)
                    AppCard(
                      child: Text(
                          context.t('Bugün onaylı randevun yok.',
                              'No confirmed appointments today.'),
                          style: txt(14.5, 500, c.textSecondary)),
                    ),
                  for (final a in today)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppointmentTile(a)),
                ] else ...[
                  _Recent(all),
                  if (upcoming.length > 1) ...[
                    SectionTitle(context.t('Sıradakiler', 'Coming up'),
                        action: context.t('Tümü', 'See all'),
                        onAction: () => ShellScreen.goTo(context, 2)),
                    for (final a in upcoming.skip(1).take(4))
                      Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppointmentTile(a, showDate: true)),
                  ] else
                    const _Suggestions(),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _VerifyBanner extends StatefulWidget {
  const _VerifyBanner();
  @override
  State<_VerifyBanner> createState() => _VerifyBannerState();
}

class _VerifyBannerState extends State<_VerifyBanner> {
  bool _busy = false;

  Future<void> _tap() async {
    final session = context.read<Session>();
    setState(() => _busy = true);
    try {
      if (await session.auth.refreshEmailVerified()) {
        session.refresh();
        return;
      }
      await session.auth.sendEmailVerification();
      if (mounted) {
        context.toast(context.t('Doğrulama bağlantısı e-postana gönderildi.',
            'Verification link sent to your email.'));
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        color: c.isDark
            ? c.warning.withValues(alpha: 0.12)
            : const Color(0xFFFFF0DB),
        outlined: false,
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(children: [
          Icon(Icons.mark_email_unread_outlined, size: 20, color: c.warning),
          const SizedBox(width: 12),
          Expanded(
              child: Text(
                  context.t('5 gün içinde e-postanı doğrula.',
                      'Verify your email within 5 days.'),
                  style: txt(14, 600, c.textPrimary))),
          TextButton(
              onPressed: _busy ? null : _tap,
              child: Text(context.t('Gönder', 'Send link'),
                  style: txt(14, 700, c.warning))),
        ]),
      ),
    );
  }
}

class _NextAppointment extends StatelessWidget {
  final AppointmentModel? appointment;
  const _NextAppointment(this.appointment);

  String _until(BuildContext context, DateTime start) {
    final left = start.difference(DateTime.now());
    if (left.isNegative) return context.t('Şu an', 'Now');
    if (left.inHours < 1) {
      return context.t(
          '${left.inMinutes + 1} dk sonra', 'in ${left.inMinutes + 1} min');
    }
    if (left.inHours < 24) {
      return context.t('${left.inHours} sa sonra', 'in ${left.inHours} h');
    }
    return fmtShort(context, start);
  }

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    if (a == null) {
      return HeroPanel(
        onTap: () => ShellScreen.goTo(context, 1),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const IconChip(Icons.event_available_rounded,
              color: OnHero.mint, size: 46),
          const SizedBox(height: 20),
          Text(context.t('Yaklaşan randevun yok', 'No upcoming appointments'),
              style: txt(24, 800, Colors.white, spacing: -0.7, height: 1.2)),
          const SizedBox(height: 6),
          Text(
              context.t('Bir işletme ya da kişi bul, boş saatini seç.',
                  'Find a business or person and pick an open time.'),
              style: txt(15, 500, OnHero.soft, height: 1.5)),
          const SizedBox(height: 20),
          AppButton(context.t('Randevu al', 'Book now'),
              compact: true,
              kind: ButtonKind.light,
              icon: Icons.search_rounded,
              onPressed: () => ShellScreen.goTo(context, 1)),
        ]),
      );
    }
    final session = context.watch<Session>();
    final other = session.person(otherParty(session, a));
    return HeroPanel(
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppointmentDetailScreen(id: a.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(context.t('Sıradaki randevun', 'Up next'),
                    style: txt(14, 600, OnHero.soft)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: const ShapeDecoration(
                    color: OnHero.mint, shape: StadiumBorder()),
                child: Text(_until(context, a.dateTime),
                    style: txt(12.5, 800, OnHero.bottom)),
              ),
            ]),
            const SizedBox(height: 8),
            Text(fmtTime(context, a.dateTime),
                style: txt(60, 800, Colors.white, spacing: -3, height: 1.1)),
            Text(
                '${fmtRelativeDay(context, a.dateTime)} · ${fmtDuration(context, a.duration)}',
                style: txt(15, 600, OnHero.soft)),
          ]),
        ),
        Container(
          color: Colors.black.withValues(alpha: 0.16),
          padding: const EdgeInsets.fromLTRB(22, 14, 16, 14),
          child: Row(children: [
            Avatar(other, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(15.5, 700, Colors.white)),
                    Text(personName(context, otherParty(session, a)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(13.5, 500, OnHero.soft)),
                  ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: OnHero.soft),
          ]),
        ),
      ]),
    );
  }
}

class _BusinessSummary extends StatelessWidget {
  final List<AppointmentModel> today;
  final List<AppointmentModel> upcoming;
  final List<AppointmentModel> requests;
  const _BusinessSummary(
      {required this.today, required this.upcoming, required this.requests});

  @override
  Widget build(BuildContext context) {
    final me = context.watch<Session>().me;
    final weekEnd = DateTime.now().add(const Duration(days: 7));
    final week = upcoming.where((a) => a.dateTime.isBefore(weekEnd)).length;
    final left = today.where((a) => !a.isPast).toList();
    final income = today
        .where((a) => a.receiverId == me.id)
        .fold<num>(0, (sum, a) => sum + (a.price ?? 0));
    Widget stat(String value, String label, [Color color = Colors.white]) =>
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, maxLines: 1, style: txt(23, 800, color, spacing: -0.8)),
            Text(label, style: txt(12.5, 600, OnHero.soft)),
          ]),
        );
    return HeroPanel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            left.isEmpty
                ? (today.isEmpty
                    ? context.t('Bugün randevun yok', 'Nothing booked today')
                    : context.t('Bugünün randevuları bitti', 'Done for today'))
                : left.first.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: txt(24, 800, Colors.white, spacing: -0.7, height: 1.2)),
        if (left.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
              context.t('Sıradaki, ${fmtTime(context, left.first.dateTime)}',
                  'Next, ${fmtTime(context, left.first.dateTime)}'),
              style: txt(15, 700, OnHero.mint)),
        ],
        const SizedBox(height: 22),
        _DayLine(me: me, today: today),
        const SizedBox(height: 22),
        Row(children: [
          stat('${today.length}', context.t('Bugün', 'Today')),
          stat('$week', context.t('7 gün', '7 days')),
          stat('${requests.length}', context.t('Bekleyen', 'Pending'),
              requests.isEmpty ? Colors.white : OnHero.apricot),
          if (income > 0)
            stat(fmtPrice(context, income),
                context.t('Bugün tutar', "Today's total")),
        ]),
      ]),
    );
  }
}

/// Açılıştan kapanışa gün: dolu saatler ve şu anki an.
class _DayLine extends StatelessWidget {
  final UserModel me;
  final List<AppointmentModel> today;
  const _DayLine({required this.me, required this.today});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final from = atTime(now, me.availableHours['start'] ?? '09:00');
    final to = atTime(now, me.availableHours['end'] ?? '18:00');
    final total = to.difference(from).inMinutes;
    if (total <= 0) return const SizedBox.shrink();
    double at(DateTime d) => (d.difference(from).inMinutes / total).clamp(0, 1);
    return Semantics(
      label: context.t(
          'Bugün ${today.length} dolu saat', '${today.length} booked today'),
      child: ExcludeSemantics(
        child: Column(children: [
          LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth;
            return SizedBox(
              height: 34,
              child: Stack(children: [
                Container(
                    decoration: BoxDecoration(
                        color: OnHero.faint,
                        borderRadius: BorderRadius.circular(11))),
                for (final a in today)
                  if (a.endTime.isAfter(from) && a.dateTime.isBefore(to))
                    Positioned(
                      left: w * at(a.dateTime) + 1,
                      width: (w * (at(a.endTime) - at(a.dateTime)) - 2)
                          .clamp(4.0, w),
                      top: 4,
                      bottom: 4,
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: a.isPast
                                  ? OnHero.soft.withValues(alpha: 0.45)
                                  : OnHero.mint,
                              borderRadius: BorderRadius.circular(7))),
                    ),
                if (now.isAfter(from) && now.isBefore(to))
                  Positioned(
                    left: (w * at(now) - 1.5).clamp(0, w - 3),
                    width: 3,
                    top: 0,
                    bottom: 0,
                    child: const DecoratedBox(
                        decoration: BoxDecoration(
                            color: OnHero.apricot,
                            borderRadius:
                                BorderRadius.all(Radius.circular(2)))),
                  ),
              ]),
            );
          }),
          const SizedBox(height: 7),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(fmtTime(context, from), style: txt(12, 600, OnHero.soft)),
            Text(fmtTime(context, to), style: txt(12, 600, OnHero.soft)),
          ]),
        ]),
      ),
    );
  }
}

/// İşletme randevu almaya hazır olana kadar eksikleri gösterir.
class _SetupSteps extends StatelessWidget {
  final UserModel me;
  const _SetupSteps(this.me);

  @override
  Widget build(BuildContext context) {
    final steps = [
      if (me.services.isEmpty)
        (
          Icons.sell_outlined,
          context.t('Hizmetlerini ekle', 'Add your services'),
          context.t('Müşteriler süre ve fiyatı görerek randevu alır.',
              'Customers book with a clear duration and price.'),
          const ServicesScreen() as Widget
        ),
      // Eski kayıtlarda "configured" yok; saatleri değişmişse ayarlanmıştır.
      if (me.appointmentSettings['configured'] != true &&
          me.availableDays.length == 7 &&
          me.availableHours['start'] == '09:00' &&
          me.availableHours['end'] == '18:00')
        (
          Icons.schedule_rounded,
          context.t('Çalışma saatlerini ayarla', 'Set your hours'),
          context.t('Şu an her gün 09:00 ile 18:00 arası açık.',
              'Currently open every day, 09:00 to 18:00.'),
          const AppointmentSettingsScreen()
        ),
      if ((me.photoURL ?? '').isEmpty || (me.bio ?? '').isEmpty)
        (
          Icons.photo_camera_outlined,
          context.t('Fotoğraf ve tanıtım ekle', 'Add a photo and intro'),
          context.t('Keşfette seni daha kolay tanısınlar.',
              'Help people recognise you in Discover.'),
          const EditProfileScreen()
        ),
    ];
    if (steps.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(context.t('Kurulumu tamamla', 'Finish setting up')),
      TileGroup(children: [
        for (final s in steps)
          AppTile(
              icon: s.$1,
              title: s.$2,
              subtitle: s.$3,
              onTap: () => context.push(s.$4)),
      ]),
    ]);
  }
}

/// Daha önce randevu alınan kişiler: tek dokunuşla tekrar.
class _Recent extends StatelessWidget {
  final List<AppointmentModel> all;
  const _Recent(this.all);

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final c = context.c;
    final ids = all.reversed
        .where((a) => a.senderId == session.me.id)
        .map((a) => a.receiverId)
        .toSet()
        .take(8);
    final people = ids.map(session.person).whereType<UserModel>().toList();
    if (people.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(context.t('Tekrar randevu al', 'Book again')),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(children: [
          for (final p in people)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push(CreateAppointmentScreen(host: p)),
                onLongPress: () => context.push(ProfileScreen(userId: p.id)),
                child: SizedBox(
                  width: 84,
                  child: Column(children: [
                    Avatar(p, size: 60),
                    const SizedBox(height: 8),
                    Text(p.displayName,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: txt(12.5, 600, c.textPrimary, height: 1.25)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    ]);
  }
}

/// Takvimi boş kullanıcıya randevu alabileceği birkaç kişi ve işletme.
class _Suggestions extends StatefulWidget {
  const _Suggestions();
  @override
  State<_Suggestions> createState() => _SuggestionsState();
}

class _SuggestionsState extends State<_Suggestions> {
  late final Future<List<UserModel>> _users =
      context.read<Session>().auth.getAllUsers();

  @override
  Widget build(BuildContext context) {
    final me = context.watch<Session>().me;
    return FutureBuilder<List<UserModel>>(
      future: _users,
      builder: (context, snap) {
        final open = (snap.data ?? const <UserModel>[])
            .where((u) =>
                (!u.isBusiness || u.services.isNotEmpty) &&
                bookingBlocker(me, u) == null)
            .toList();
        // Takip edilenler önce, sonra kişi ve işletme karışık.
        final known = open.where((u) => me.following.contains(u.id));
        final people = open.where((u) => !u.isBusiness).take(2);
        final shops = open.where((u) => u.isBusiness).take(2);
        final list =
            {...known.take(4), ...people, ...shops, ...open}.take(4).toList();
        // Ek içerik: yüklenemezse ana sayfayı bozmadan görünmez kalır.
        if (list.isEmpty) return const SizedBox.shrink();
        return Column(children: [
          SectionTitle(context.t('Randevu alabileceklerin', 'Book with'),
              action: context.t('Tümü', 'See all'),
              onAction: () => ShellScreen.goTo(context, 1)),
          for (final u in list)
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PersonCard(u)),
        ]);
      },
    );
  }
}
