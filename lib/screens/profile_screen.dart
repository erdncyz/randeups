import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/user_model.dart';
import '../providers/session.dart';
import '../services/appointment_service.dart';
import '../ui/categories.dart';
import '../ui/kit.dart';
import 'appointment_settings_screen.dart';
import 'chat_screen.dart';
import 'create_appointment_screen.dart';
import 'edit_profile_screen.dart';
import 'followers_following_screen.dart';
import 'services_screen.dart';
import 'settings_screen.dart';

/// [userId] boşsa kendi profilim.
class ProfileScreen extends StatelessWidget {
  final String? userId;
  const ProfileScreen({super.key, this.userId});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final mine = userId == null || userId == session.me.id;
    if (mine) {
      return AppPage(
        title: context.t('Profil', 'Profile'),
        actions: [
          IconButton(
              tooltip: context.t('Ayarlar', 'Settings'),
              onPressed: () => context.push(const SettingsScreen()),
              icon: const Icon(Icons.settings_outlined)),
        ],
        body: _ProfileBody(user: session.me, mine: true),
      );
    }
    return StreamView<UserModel?>(
      key: ValueKey(userId),
      stream: () => session.auth.streamUser(userId!),
      loading: const AppPage(body: ListSkeleton(kind: SkeletonKind.profile)),
      builder: (context, user) => AppPage(
        actions: [if (user != null) _Menu(user)],
        body: user == null
            ? EmptyView(
                icon: Icons.person_off_outlined,
                title: context.t('Hesap bulunamadı', 'Account not found'),
                message: context.t('Bu hesap silinmiş olabilir.',
                    'This account may have been deleted.'))
            : _ProfileBody(user: user, mine: false),
      ),
    );
  }
}

Uri? _linkUri(String raw) {
  final s = raw.trim();
  final uri = Uri.tryParse(s.contains('://') ? s : 'https://$s');
  return uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.contains('.')
      ? uri
      : null;
}

class _ProfileBody extends StatelessWidget {
  final UserModel user;
  final bool mine;
  const _ProfileBody({required this.user, required this.mine});

  Future<void> _launch(BuildContext context, Uri uri) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && context.mounted) {
      context.toast(context.t('Açılamadı.', "Couldn't open."), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final me = context.watch<Session>().me;
    final visible =
        mine || !user.isPrivateProfile || me.following.contains(user.id);
    final links = [
      for (final l in user.socialMediaLinks)
        if (_linkUri(l) != null) l
    ];

    Widget count(int n, String label, int tab) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: visible
                ? () => context.push(
                    FollowersFollowingScreen(userId: user.id, initialTab: tab))
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(children: [
                Text('$n', style: txt(20, 800, c.textPrimary, spacing: -0.4)),
                Text(label, style: txt(13.5, 500, c.textSecondary)),
              ]),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        SizedBox(
          height: 166,
          child: Stack(alignment: Alignment.topCenter, children: [
            const SizedBox(
                height: 116,
                width: double.infinity,
                child: HeroPanel(child: SizedBox.expand())),
            Positioned(
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                    color: c.background,
                    borderRadius:
                        BorderRadius.circular(user.isBusiness ? 33 : 60)),
                child: Avatar(user, size: 100),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(
              child: Text(user.displayName,
                  textAlign: TextAlign.center,
                  style: txt(26, 800, c.textPrimary, spacing: -0.8))),
          if (user.isPrivateProfile) ...[
            const SizedBox(width: 6),
            Icon(Icons.lock_outline_rounded, size: 18, color: c.textSecondary),
          ],
        ]),
        if (user.isBusiness) ...[
          const SizedBox(height: 8),
          Center(
              child: Pill(categoryName(context, user.category),
                  color: c.businessTone, icon: categoryIcon(user.category))),
        ],
        if ((user.bio ?? '').isNotEmpty && visible) ...[
          const SizedBox(height: 12),
          Text(user.bio!,
              textAlign: TextAlign.center,
              style: txt(15, 500, c.textSecondary, height: 1.5)),
        ],
        const SizedBox(height: 12),
        Row(children: [
          count(user.followers.length, context.t('Takipçi', 'Followers'), 0),
          Container(width: 1, height: 28, color: c.border),
          count(user.following.length, context.t('Takip', 'Following'), 1),
        ]),
        const SizedBox(height: 14),
        if (mine)
          AppButton(context.t('Profili düzenle', 'Edit profile'),
              kind: ButtonKind.soft,
              onPressed: () => context.push(const EditProfileScreen()))
        else
          _Actions(user),
        if (mine) ...[
          const SizedBox(height: 24),
          TileGroup(children: [
            if (user.isBusiness)
              AppTile(
                  icon: Icons.list_alt_rounded,
                  title: context.t('Hizmetler', 'Services'),
                  subtitle: user.services.isEmpty
                      ? context.t(
                          'Henüz hizmet eklemedin', "You haven't added any yet")
                      : context.t('${user.services.length} hizmet',
                          '${user.services.length} listed'),
                  onTap: () => context.push(const ServicesScreen())),
            AppTile(
                icon: Icons.schedule_rounded,
                title: context.t('Müsaitlik', 'Availability'),
                subtitle:
                    '${user.availableHours['start']} – ${user.availableHours['end']}',
                onTap: () => context.push(const AppointmentSettingsScreen())),
          ]),
        ],
        if (!visible) ...[
          const SizedBox(height: 32),
          EmptyView(
              icon: Icons.lock_outline_rounded,
              title: context.t('Bu hesap gizli', 'This account is private'),
              message: context.t(
                  'Ayrıntıları görmek ve randevu almak için takip isteği gönder.',
                  'Send a follow request to see details and book.')),
        ] else ...[
          if (!mine && user.services.isNotEmpty) ...[
            SectionTitle(context.t('Hizmetler', 'Services')),
            for (final s in user.services)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ServiceRow(s,
                    trailing: Icon(Icons.chevron_right_rounded,
                        color: c.textTertiary),
                    onTap: () => context
                        .push(CreateAppointmentScreen(host: user, service: s))),
              ),
          ],
          if (user.isBusiness &&
              (user.phone.isNotEmpty || user.address.isNotEmpty)) ...[
            SectionTitle(context.t('İletişim', 'Contact')),
            TileGroup(children: [
              if (user.phone.isNotEmpty)
                AppTile(
                    icon: Icons.phone_outlined,
                    title: user.phone,
                    onTap: () => _launch(
                        context,
                        Uri(
                            scheme: 'tel',
                            path:
                                user.phone.replaceAll(RegExp(r'[^\d+]'), '')))),
              if (user.address.isNotEmpty)
                AppTile(
                    icon: Icons.place_outlined,
                    title: user.address,
                    onTap: () => _launch(
                        context,
                        Uri.https('www.google.com', '/maps/search/',
                            {'api': '1', 'query': user.address}))),
            ]),
          ],
          if (!mine) ...[
            SectionTitle(context.t('Müsait günler', 'Open days')),
            Row(children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Container(
                    height: 42,
                    margin: EdgeInsets.only(right: i == 6 ? 0 : 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: user.availableDays.contains(i + 1)
                            ? c.brandSoft
                            : Colors.transparent,
                        border: Border.all(
                            color: user.availableDays.contains(i + 1)
                                ? Colors.transparent
                                : c.border),
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(weekdayShort(context)[i],
                        textScaler: TextScaler.noScaling,
                        style: txt(
                            12.5,
                            700,
                            user.availableDays.contains(i + 1)
                                ? c.link
                                : c.textTertiary)),
                  ),
                ),
            ]),
            const SizedBox(height: 10),
            Text(
                '${user.availableHours['start']} – ${user.availableHours['end']}',
                style: txt(14.5, 600, c.textSecondary)),
          ],
          if (user.interests.isNotEmpty) ...[
            SectionTitle(context.t('İlgi alanları', 'Interests')),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final i in user.interests) Pill(i, color: c.link),
            ]),
          ],
          if (links.isNotEmpty) ...[
            SectionTitle(context.t('Bağlantılar', 'Links')),
            TileGroup(children: [
              for (final l in links)
                AppTile(
                    icon: Icons.link_rounded,
                    title: l.replaceFirst(RegExp(r'^https?://(www\.)?'), ''),
                    onTap: () => _launch(context, _linkUri(l)!)),
            ]),
          ],
        ],
      ],
    );
  }
}

class _Actions extends StatefulWidget {
  final UserModel user;
  const _Actions(this.user);
  @override
  State<_Actions> createState() => _ActionsState();
}

class _ActionsState extends State<_Actions> {
  bool _busy = false;

  Future<void> _follow(Session session) async {
    final id = widget.user.id;
    final auth = session.auth;
    setState(() => _busy = true);
    try {
      if (session.me.following.contains(id)) {
        final ok = !widget.user.isPrivateProfile ||
            await confirm(context,
                title: context.t('Takip bırakılsın mı?', 'Unfollow?'),
                message: context.t(
                    'Bu hesap gizli. Tekrar takip etmek için istek göndermen gerekir.',
                    'This account is private. To follow again you will need to send a request.'),
                action: context.t('Takibi bırak', 'Unfollow'));
        if (ok) await auth.unfollowUser(id);
      } else if (session.me.sentFollowRequests.contains(id)) {
        await auth.cancelFollowRequest(id);
      } else {
        await auth.followUser(id);
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final user = widget.user;
    final me = session.me;
    if (me.blockedUsers.contains(user.id)) {
      return AppButton(context.t('Engeli kaldır', 'Unblock'),
          kind: ButtonKind.outline, loading: _busy, onPressed: () async {
        setState(() => _busy = true);
        try {
          await session.auth.unblockUser(user.id);
        } catch (e) {
          if (context.mounted) context.toastError(e);
        } finally {
          if (mounted) setState(() => _busy = false);
        }
      });
    }
    final following = me.following.contains(user.id);
    final requested = me.sentFollowRequests.contains(user.id);
    final canBook = bookingBlocker(me, user) == null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (canBook) ...[
        AppButton(context.t('Randevu al', 'Book'),
            onPressed: () => context.push(CreateAppointmentScreen(host: user))),
        const SizedBox(height: 10),
      ],
      Row(children: [
        Expanded(
          child: AppButton(
              following
                  ? context.t('Takiptesin', 'Following')
                  : requested
                      ? context.t('İstek gönderildi', 'Requested')
                      : context.t('Takip et', 'Follow'),
              icon: following ? Icons.check_rounded : null,
              kind: following || requested
                  ? ButtonKind.outline
                  : canBook
                      ? ButtonKind.soft
                      : ButtonKind.primary,
              loading: _busy,
              onPressed: () => _follow(session)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppButton(context.t('Mesaj', 'Message'),
              kind: ButtonKind.outline,
              onPressed: () => context.push(ChatScreen(userId: user.id))),
        ),
      ]),
    ]);
  }
}

class _Menu extends StatelessWidget {
  final UserModel user;
  const _Menu(this.user);

  Future<void> _block(BuildContext context) async {
    final auth = context.read<Session>().auth;
    final ok = await confirm(context,
        title: context.t('${user.displayName} engellensin mi?',
            'Block ${user.displayName}?'),
        message: context.t(
            'Sana mesaj gönderemez ve randevu alamaz. Birbirinizi takip etmeyi bırakırsınız.',
            "They can't message you or book with you, and you'll stop following each other."),
        action: context.t('Engelle', 'Block'));
    if (!ok) return;
    try {
      await auth.blockUser(user.id);
      if (context.mounted) {
        context.toast(context.t('Engellendi.', 'Blocked.'));
      }
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  void _report(BuildContext context) => showSheet<void>(context,
      title: context.t('Şikâyet et', 'Report'),
      builder: (sheet) => _ReportForm(user: user, parent: context));

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final blocked = context.watch<Session>().me.blockedUsers.contains(user.id);
    return PopupMenuButton<void>(
      tooltip: context.t('Seçenekler', 'Options'),
      itemBuilder: (_) => [
        PopupMenuItem(
            onTap: () => _report(context),
            child: Text(context.t('Şikâyet et', 'Report'),
                style: txt(15, 600, c.textPrimary))),
        if (!blocked)
          PopupMenuItem(
              onTap: () => _block(context),
              child: Text(context.t('Engelle', 'Block'),
                  style: txt(15, 600, c.error))),
      ],
    );
  }
}

class _ReportForm extends StatefulWidget {
  final UserModel user;
  final BuildContext parent;
  const _ReportForm({required this.user, required this.parent});
  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _details = TextEditingController();
  String _reason = 'spam';
  bool _busy = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await context
          .read<Session>()
          .auth
          .reportUser(widget.user.id, _reason, _details.text.trim());
      if (!mounted) return;
      Navigator.pop(context);
      if (widget.parent.mounted) {
        widget.parent.toast(
            widget.parent.t('Şikâyetin iletildi.', 'Your report was sent.'));
      }
    } catch (e) {
      debugPrint('Report failed: $e');
      if (!mounted) return;
      Navigator.pop(context);
      if (widget.parent.mounted) widget.parent.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reasons = {
      'spam': context.t('Spam', 'Spam'),
      'fake': context.t('Sahte hesap', 'Fake account'),
      'harassment': context.t('Taciz veya hakaret', 'Harassment'),
      'other': context.t('Diğer', 'Other'),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final e in reasons.entries)
          PickChip(e.value,
              selected: _reason == e.key,
              onTap: () => setState(() => _reason = e.key)),
      ]),
      const SizedBox(height: 16),
      AppField(
          controller: _details,
          label: context.t('Açıklama (isteğe bağlı)', 'Details (optional)'),
          maxLines: 3,
          maxLength: 500,
          capitalization: TextCapitalization.sentences),
      const SizedBox(height: 16),
      AppButton(context.t('Şikâyeti gönder', 'Send report'),
          loading: _busy, onPressed: _send),
    ]);
  }
}
