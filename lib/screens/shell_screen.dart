import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/kit.dart';
import 'appointments_screen.dart';
import 'auth_layout.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'discover_screen.dart';
import 'messages_screen.dart';
import 'profile_screen.dart';

/// Ana gezinme: telefonda alt çubuk, geniş ekranda yan menü.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  static void goTo(BuildContext context, int tab) =>
      context.findAncestorStateOfType<_ShellScreenState>()?._select(tab);

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _tab = 0;
  final _visited = {0};

  void _select(int i) => setState(() {
        _tab = i;
        _visited.add(i);
      });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final session = context.watch<Session>();
    final business = session.me.isBusiness;
    final items = <(IconData, IconData, String, int, Widget)>[
      (
        Icons.home_outlined,
        Icons.home_rounded,
        business ? context.t('Bugün', 'Today') : context.t('Ana sayfa', 'Home'),
        0,
        const DashboardScreen()
      ),
      business
          ? (
              Icons.calendar_month_outlined,
              Icons.calendar_month_rounded,
              context.t('Takvim', 'Calendar'),
              0,
              const CalendarScreen()
            )
          : (
              Icons.search_rounded,
              Icons.search_rounded,
              context.t('Keşfet', 'Discover'),
              0,
              const DiscoverScreen()
            ),
      (
        Icons.event_note_outlined,
        Icons.event_note_rounded,
        context.t('Randevular', 'Bookings'),
        session.incomingRequests.length,
        const AppointmentsScreen()
      ),
      (
        Icons.chat_bubble_outline_rounded,
        Icons.chat_bubble_rounded,
        context.t('Mesajlar', 'Messages'),
        session.unreadMessages,
        const MessagesScreen()
      ),
      (
        Icons.person_outline_rounded,
        Icons.person_rounded,
        context.t('Profil', 'Profile'),
        0,
        const ProfileScreen()
      ),
    ];
    final body = IndexedStack(index: _tab, children: [
      for (var i = 0; i < items.length; i++)
        _visited.contains(i) ? items[i].$5 : const SizedBox.shrink(),
    ]);

    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: context.isWide
          ? Scaffold(
              backgroundColor: c.background,
              body: Row(children: [
                Container(
                  width: 248,
                  decoration: BoxDecoration(
                      color: c.surface,
                      border: Border(right: BorderSide(color: c.border))),
                  child: SafeArea(
                    child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(10, 12, 10, 28),
                            child: Align(
                                alignment: Alignment.centerLeft,
                                child: Wordmark(size: 28)),
                          ),
                          for (var i = 0; i < items.length; i++)
                            _SideItem(
                                icon: i == _tab ? items[i].$2 : items[i].$1,
                                label: items[i].$3,
                                badge: items[i].$4,
                                selected: i == _tab,
                                onTap: () => _select(i)),
                        ]),
                  ),
                ),
                Expanded(child: body),
              ]),
            )
          : Scaffold(
              backgroundColor: c.background,
              body: body,
              bottomNavigationBar: DecoratedBox(
                decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.border))),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: c.surface,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    height: 66,
                    indicatorColor: c.brandSoft,
                    labelTextStyle: WidgetStateProperty.resolveWith((s) => txt(
                        11.5,
                        s.contains(WidgetState.selected) ? 700 : 600,
                        s.contains(WidgetState.selected)
                            ? c.link
                            : c.textSecondary)),
                  ),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.1,
                    child: NavigationBar(
                      selectedIndex: _tab,
                      onDestinationSelected: _select,
                      destinations: [
                        for (final i in items)
                          NavigationDestination(
                            icon: CountBadge(
                                count: i.$4,
                                child: Icon(i.$1,
                                    size: 24, color: c.textSecondary)),
                            selectedIcon: CountBadge(
                                count: i.$4,
                                child:
                                    Icon(i.$2, size: 24, color: c.link)),
                            label: i.$3,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _SideItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final bool selected;
  final VoidCallback onTap;
  const _SideItem(
      {required this.icon,
      required this.label,
      required this.badge,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? c.brandSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(children: [
                Icon(icon, size: 22, color: selected ? c.link : c.textSecondary),
                const SizedBox(width: 14),
                Expanded(
                    child: Text(label,
                        style: txt(15, selected ? 700 : 600,
                            selected ? c.link : c.textPrimary))),
                if (badge > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: ShapeDecoration(
                        color: c.error, shape: const StadiumBorder()),
                    child: Text('$badge',
                        style: txt(12, 800,
                            c.isDark ? c.background : Colors.white)),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
