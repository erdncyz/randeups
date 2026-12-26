import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/kit.dart';
import '../ui/people.dart';

class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final ids = session.me.blockedUsers;
    return AppPage(
      title: context.t('Engellenenler', 'Blocked accounts'),
      body: ids.isEmpty
          ? EmptyView(
              icon: Icons.block_rounded,
              title: context.t('Engellediğin kimse yok', 'No blocked accounts'),
              message: context.t(
                  'Birini profilindeki menüden engelleyebilirsin.',
                  'You can block someone from the menu on their profile.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                for (final id in ids)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Avatar(session.person(id), size: 46),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Text(
                              personName(context, id),
                              style: txt(16, 700, context.c.textPrimary))),
                      const SizedBox(width: 10),
                      AppButton(context.t('Engeli kaldır', 'Unblock'),
                          kind: ButtonKind.outline,
                          compact: true, onPressed: () async {
                        try {
                          await session.auth.unblockUser(id);
                        } catch (e) {
                          if (context.mounted) context.toastError(e);
                        }
                      }),
                    ]),
                  ),
              ],
            ),
    );
  }
}
