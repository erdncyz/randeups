import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/session.dart';
import '../ui/categories.dart';
import '../ui/kit.dart';
import 'profile_screen.dart';

/// Türkçe büyük/küçük harf ve aksan farklarını yok sayan arama metni.
String foldText(String s) {
  const map = {
    'İ': 'i', 'I': 'i', 'ı': 'i', 'Ş': 's', 'ş': 's', 'Ğ': 'g', 'ğ': 'g',
    'Ü': 'u', 'ü': 'u', 'Ö': 'o', 'ö': 'o', 'Ç': 'c', 'ç': 'c', //
  };
  return s.split('').map((ch) => map[ch] ?? ch).join().toLowerCase();
}

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _search = TextEditingController();
  List<UserModel>? _users;
  bool _failed = false;
  String _kind = 'all';
  String? _category;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final session = context.read<Session>();
    try {
      final users = await session.auth.getAllUsers();
      users.forEach(session.remember);
      if (mounted) {
        setState(() {
          _users = users;
          _failed = false;
        });
      }
    } catch (e) {
      debugPrint('Discover failed: $e');
      if (mounted) setState(() => _failed = _users == null);
    }
  }

  List<UserModel> _visible(BuildContext context, UserModel me) {
    final q = foldText(_search.text.trim());
    return (_users ?? []).where((u) {
      if (me.blockedUsers.contains(u.id) || u.blockedUsers.contains(me.id)) {
        return false;
      }
      if (_kind != 'all' && u.isBusiness != (_kind == 'business')) {
        return false;
      }
      if (_kind == 'business' && _category != null && u.category != _category) {
        return false;
      }
      if (q.isEmpty) return true;
      return foldText([
        u.displayName,
        u.bio ?? '',
        u.address,
        ...u.interests,
        ...u.services.map((s) => s.name),
        if (u.isBusiness) categoryName(context, u.category),
      ].join(' '))
          .contains(q);
    }).toList()
      ..sort((a, b) => b.followers.length.compareTo(a.followers.length));
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<Session>().me;
    final users = _visible(context, me);
    return AppPage(
      maxWidth: 720,
      title: context.t('Keşfet', 'Discover'),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: SearchField(
              controller: _search,
              hint: context.t('İsim, hizmet veya konum ara',
                  'Search name, service or place'),
              onChanged: (_) => setState(() {})),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Segmented(
              options: {
                'all': context.t('Tümü', 'All'),
                'personal': context.t('Kişiler', 'People'),
                'business': context.t('İşletmeler', 'Businesses'),
              },
              value: _kind,
              onChanged: (v) => setState(() => _kind = v)),
        ),
        if (_kind == 'business')
          SizedBox(
            height: 68,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              children: [
                for (final id in <String?>[null, ...businessCategories.keys])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: PickChip(
                        id == null
                            ? context.t('Tümü', 'All')
                            : categoryName(context, id),
                        icon: id == null ? null : categoryIcon(id),
                        selected: _category == id,
                        onTap: () => setState(() => _category = id)),
                  ),
              ],
            ),
          )
        else
          const SizedBox(height: 14),
        Expanded(
          child: _failed
              ? ErrorRetry(onRetry: _load)
              : _users == null
                  ? const ListSkeleton(kind: SkeletonKind.person)
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: users.isEmpty
                          ? ListView(children: [
                              EmptyView(
                                icon: Icons.search_off_rounded,
                                title: context.t(
                                    'Sonuç yok', 'Nothing found'),
                                message: _search.text.isEmpty
                                    ? context.t(
                                        'Bu bölümde henüz kimse yok.',
                                        'No one is listed here yet.')
                                    : context.t(
                                        'Farklı bir kelime veya kategori dene.',
                                        'Try another word or category.'),
                              )
                            ])
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 0, 20, 32),
                              itemCount: users.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) => PersonCard(users[i])),
                    ),
        ),
      ]),
    );
  }
}

class PersonCard extends StatelessWidget {
  final UserModel user;
  final Widget? trailing;
  const PersonCard(this.user, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = user;
    final paid = u.services.where((s) => s.price > 0).map((s) => s.price);
    final sub = u.isBusiness
        ? [
            categoryName(context, u.category),
            if (u.address.isNotEmpty) u.address
          ].join(' · ')
        : ((u.bio ?? '').isNotEmpty
            ? u.bio!
            : context.t('${u.followers.length} takipçi',
                '${u.followers.length} followers'));
    return AppCard(
      onTap: () => context.push(ProfileScreen(userId: u.id)),
      child: Row(children: [
        Avatar(u, size: 58),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: txt(16, 700, c.textPrimary)),
            const SizedBox(height: 2),
            Text(sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: txt(13.5, 500, c.textSecondary)),
            if (paid.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                  context.t(
                      'Başlangıç ${fmtPrice(context, paid.reduce((a, b) => a < b ? a : b))}',
                      'From ${fmtPrice(context, paid.reduce((a, b) => a < b ? a : b))}'),
                  style: txt(13.5, 700, c.link)),
            ],
          ]),
        ),
        trailing ?? Icon(Icons.chevron_right_rounded, color: c.textTertiary),
      ]),
    );
  }
}
