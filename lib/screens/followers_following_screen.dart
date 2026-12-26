import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/session.dart';
import '../ui/kit.dart';
import 'discover_screen.dart';

class FollowersFollowingScreen extends StatefulWidget {
  final String userId;
  final int initialTab;
  const FollowersFollowingScreen(
      {super.key, required this.userId, this.initialTab = 0});

  @override
  State<FollowersFollowingScreen> createState() =>
      _FollowersFollowingScreenState();
}

class _FollowersFollowingScreenState extends State<FollowersFollowingScreen> {
  late int _tab = widget.initialTab;
  late Future<(List<UserModel>, List<UserModel>)> _data = _load();

  Future<(List<UserModel>, List<UserModel>)> _load() async {
    final auth = context.read<Session>().auth;
    final user = await auth.getUserProfile(widget.userId);
    final lists = await Future.wait([
      auth.getUsersByIds(user.followers),
      auth.getUsersByIds(user.following),
    ]);
    return (lists[0], lists[1]);
  }

  @override
  Widget build(BuildContext context) => AppPage(
        title: context.t('Bağlantılar', 'Connections'),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Segmented(
                options: {
                  0: context.t('Takipçi', 'Followers'),
                  1: context.t('Takip', 'Following'),
                },
                value: _tab,
                onChanged: (v) => setState(() => _tab = v)),
          ),
          Expanded(
            child: FutureBuilder(
              future: _data,
              builder: (context, snap) {
                if (snap.hasError) {
                  return ErrorRetry(
                      onRetry: () => setState(() => _data = _load()));
                }
                if (!snap.hasData) return const ListSkeleton();
                final list = _tab == 0 ? snap.data!.$1 : snap.data!.$2;
                if (list.isEmpty) {
                  return EmptyView(
                      icon: Icons.people_outline_rounded,
                      title: _tab == 0
                          ? context.t('Henüz takipçi yok', 'No followers yet')
                          : context.t(
                              'Kimse takip edilmiyor', 'Not following anyone'),
                      message: _tab == 0
                          ? context.t('Takip edenler burada listelenir.',
                              'Followers are listed here.')
                          : context.t('Takip edilen hesaplar burada listelenir.',
                              'Followed accounts are listed here.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => PersonCard(list[i]),
                );
              },
            ),
          ),
        ]),
      );
}
