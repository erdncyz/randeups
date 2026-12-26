import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/session.dart';
import '../services/message_service.dart';
import '../ui/kit.dart';
import 'chat_screen.dart';
import 'discover_screen.dart';
import '../ui/people.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _newMessage() async {
    final user = await showSheet<UserModel>(context,
        title: context.t('Yeni mesaj', 'New message'),
        builder: (_) => const _PersonPicker());
    if (user != null && mounted) context.push(ChatScreen(userId: user.id));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final all = session.conversations;
    final q = foldText(_search.text.trim());
    final list = (all ?? <ConversationSummary>[])
        .where((c) => !session.me.blockedUsers.contains(c.otherUserId))
        .where((c) =>
            q.isEmpty ||
            foldText(session.person(c.otherUserId)?.displayName ?? '')
                .contains(q))
        .toList();
    return AppPage(
      maxWidth: 720,
      title: context.t('Mesajlar', 'Messages'),
      actions: [
        IconButton(
            tooltip: context.t('Yeni mesaj', 'New message'),
            onPressed: _newMessage,
            icon: const Icon(Icons.edit_square)),
      ],
      body: session.loadFailed && all == null
          ? ErrorRetry(onRetry: session.retry)
          : all == null
              ? const ListSkeleton()
              : all.isEmpty
                  ? EmptyView(
                      icon: Icons.forum_outlined,
                      title: context.t('Henüz mesajın yok', 'No messages yet'),
                      message: context.t(
                          'Randevu öncesi bir şey mi soracaksın? Buradan yaz.',
                          'Need to ask something before a booking? Start here.'),
                      action: context.t('Mesaj yaz', 'Write a message'),
                      onAction: _newMessage)
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                          child: SearchField(
                              controller: _search,
                              hint: context.t('Sohbet ara', 'Search chats'),
                              onChanged: (_) => setState(() {})),
                        ),
                        for (final c in list) _Row(c),
                      ],
                    ),
    );
  }
}

class _Row extends StatelessWidget {
  final ConversationSummary conversation;
  const _Row(this.conversation);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final session = context.watch<Session>();
    final other = session.person(conversation.otherUserId);
    final last = conversation.lastMessage;
    final unread = conversation.unreadCount > 0;
    return InkWell(
      onTap: () => context.push(ChatScreen(userId: conversation.otherUserId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          Avatar(other, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(
                        personName(context, conversation.otherUserId),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(16, 700, c.textPrimary))),
                const SizedBox(width: 8),
                Text(fmtAgo(context, last.timestamp),
                    style: txt(12.5, 600, unread ? c.link : c.textSecondary)),
              ]),
              const SizedBox(height: 3),
              Row(children: [
                Expanded(
                    child: Text(
                        last.senderId == session.me.id
                            ? context.t('Sen: ${last.content}',
                                'You: ${last.content}')
                            : last.content,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: txt(14.5, unread ? 700 : 500,
                            unread ? c.textPrimary : c.textSecondary))),
                if (unread) ...[
                  const SizedBox(width: 8),
                  Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                        color: c.primary, shape: const StadiumBorder()),
                    child: Text('${conversation.unreadCount}',
                        style: txt(12, 800, Colors.white)),
                  ),
                ],
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _PersonPicker extends StatefulWidget {
  const _PersonPicker();
  @override
  State<_PersonPicker> createState() => _PersonPickerState();
}

class _PersonPickerState extends State<_PersonPicker> {
  final _search = TextEditingController();
  late final Future<List<UserModel>> _users =
      context.read<Session>().auth.getAllUsers();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = context.read<Session>().me;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Column(children: [
        SearchField(
            controller: _search,
            hint: context.t('Kişi veya işletme ara',
                'Search people or businesses'),
            onChanged: (_) => setState(() {})),
        const SizedBox(height: 8),
        Expanded(
          child: FutureBuilder<List<UserModel>>(
            future: _users,
            builder: (context, snap) {
              if (snap.hasError) return const ErrorRetry();
              if (!snap.hasData) return const ListSkeleton();
              final q = foldText(_search.text.trim());
              final list = snap.data!
                  .where((u) =>
                      !me.blockedUsers.contains(u.id) &&
                      foldText(u.displayName).contains(q))
                  .toList()
                // Takip edilenler önce.
                ..sort((a, b) {
                  final fa = me.following.contains(a.id) ? 0 : 1;
                  final fb = me.following.contains(b.id) ? 0 : 1;
                  return fa != fb
                      ? fa - fb
                      : foldText(a.displayName)
                          .compareTo(foldText(b.displayName));
                });
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) => InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(context, list[i]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Avatar(list[i], size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(list[i].displayName,
                              style: txt(15.5, 600, context.c.textPrimary))),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
