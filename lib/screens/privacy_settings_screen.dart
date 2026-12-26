import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/kit.dart';
import 'blocked_users_screen.dart';

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final me = session.me;

    Future<void> run(Future<void> Function() f) async {
      try {
        await f();
      } catch (e) {
        if (context.mounted) context.toastError(e);
      }
    }

    final everyone = context.t('Herkes', 'Everyone');
    final followers = context.t('Takipçilerim', 'My followers');
    final nobody = context.t('Hiç kimse', 'No one');

    Widget choice(IconData icon, String title, String key,
        Map<String, String> options) {
      final value = me.privacySettings[key]?.toString();
      final current = options.containsKey(value) ? value! : 'everyone';
      return AppTile(
        icon: icon,
        title: title,
        subtitle: options[current],
        onTap: () => showSheet<void>(context,
            title: title,
            builder: (sheet) => TileGroup(children: [
                  for (final o in options.entries)
                    AppTile(
                        title: o.value,
                        trailing: o.key == current
                            ? Icon(Icons.check_rounded, color: context.c.link)
                            : const SizedBox.shrink(),
                        onTap: () {
                          Navigator.pop(sheet);
                          run(() =>
                              session.auth.updatePrivacySettings({key: o.key}));
                        }),
                ])),
      );
    }

    return AppPage(
      title: context.t('Gizlilik', 'Privacy'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          TileGroup(children: [
            SwitchTile(
                icon: Icons.lock_outline_rounded,
                title: context.t('Gizli hesap', 'Private account'),
                subtitle: context.t(
                    'Yalnızca onayladığın takipçiler profilini görür ve randevu alır.',
                    'Only followers you approve can see your profile and book.'),
                value: me.isPrivateProfile,
                onChanged: (v) => run(() => session.auth
                    .updateAppointmentSettings({'isPrivateProfile': v}))),
          ]),
          SectionTitle(context.t('Kimler…', 'Who can…')),
          TileGroup(children: [
            choice(
                Icons.event_outlined,
                context.t('Benden randevu alabilir', 'Book with me'),
                'whoCanSendAppointment',
                {
                  'everyone': everyone,
                  'followers': followers,
                  'nobody': nobody
                }),
            choice(
                Icons.chat_bubble_outline_rounded,
                context.t('Bana mesaj gönderebilir', 'Message me'),
                'whoCanMessage',
                {
                  'everyone': everyone,
                  'followers': followers,
                  'nobody': nobody
                }),
            choice(
                Icons.person_add_alt_rounded,
                context.t('Beni takip edebilir', 'Follow me'),
                'whoCanFollow',
                {'everyone': everyone, 'nobody': nobody}),
          ]),
          const SizedBox(height: 24),
          TileGroup(children: [
            AppTile(
                icon: Icons.block_rounded,
                title: context.t('Engellenenler', 'Blocked accounts'),
                trailing: Text('${me.blockedUsers.length}',
                    style: txt(15, 700, context.c.textSecondary)),
                onTap: () => context.push(const BlockedUsersScreen())),
          ]),
        ],
      ),
    );
  }
}
