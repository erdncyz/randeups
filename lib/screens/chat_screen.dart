import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../providers/session.dart';
import '../services/appointment_service.dart' show bookingBlocker, dateKey;
import '../ui/kit.dart';
import 'create_appointment_screen.dart';
import 'profile_screen.dart';
import '../ui/people.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  const ChatScreen({super.key, required this.userId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;
  late final _session = context.read<Session>();

  @override
  void initState() {
    super.initState();
    _session.enterChat(widget.userId);
  }

  @override
  void dispose() {
    _session.leaveChat(widget.userId);
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _input.clear();
    try {
      await context
          .read<Session>()
          .messageService
          .sendMessage(receiverId: widget.userId, content: text);
    } catch (e) {
      if (mounted) {
        // Yazılanı kaybetme.
        if (_input.text.isEmpty) _input.text = text;
        context.toastError(e);
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _focus.requestFocus();
      }
    }
  }

  Future<void> _clear() async {
    final service = context.read<Session>().messageService;
    final ok = await confirm(context,
        title: context.t('Sohbet silinsin mi?', 'Delete this chat?'),
        message: context.t(
            'Tüm mesajlar iki taraf için de kalıcı olarak silinir.',
            'All messages are permanently deleted for both of you.'),
        action: context.t('Sohbeti sil', 'Delete chat'));
    if (!ok) return;
    try {
      await service.clearConversation(widget.userId);
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  void _messageMenu(MessageModel m, bool mine) {
    final service = context.read<Session>().messageService;
    showSheet<void>(context,
        title: context.t('Mesaj', 'Message'),
        builder: (sheet) => TileGroup(children: [
              AppTile(
                  icon: Icons.copy_rounded,
                  title: context.t('Kopyala', 'Copy'),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: m.content));
                    Navigator.pop(sheet);
                  }),
              if (mine)
                AppTile(
                    icon: Icons.delete_outline_rounded,
                    danger: true,
                    title: context.t('Herkesten sil', 'Delete for everyone'),
                    onTap: () async {
                      Navigator.pop(sheet);
                      try {
                        await service.deleteMessage(m.id);
                      } catch (e) {
                        if (mounted) context.toastError(e);
                      }
                    }),
            ]));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final session = context.watch<Session>();
    final other = session.person(widget.userId);
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.surface,
        toolbarHeight: 64,
        titleSpacing: 0,
        shape: Border(bottom: BorderSide(color: c.border)),
        leading: IconButton(
            tooltip: context.t('Geri', 'Back'),
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded)),
        title: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push(ProfileScreen(userId: widget.userId)),
          child: Row(children: [
            Avatar(other, size: 40),
            const SizedBox(width: 12),
            Expanded(
                child: Text(personName(context, widget.userId),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: txt(17, 700, c.textPrimary))),
          ]),
        ),
        actions: [
          if (other != null && bookingBlocker(session.me, other) == null)
            IconButton(
                tooltip: context.t('Randevu al', 'Book'),
                onPressed: () =>
                    context.push(CreateAppointmentScreen(host: other)),
                icon: const Icon(Icons.calendar_month_outlined)),
          PopupMenuButton<void>(
            tooltip: context.t('Seçenekler', 'Options'),
            itemBuilder: (_) => [
              PopupMenuItem(
                  onTap: _clear,
                  child: Text(context.t('Sohbeti sil', 'Delete chat'),
                      style: txt(15, 600, c.error))),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Capped(
          maxWidth: 760,
          child: Column(children: [
            Expanded(
              child: StreamView<List<MessageModel>>(
                stream: () =>
                    session.messageService.getConversation(widget.userId),
                loading: const ListSkeleton(
                    kind: SkeletonKind.chat,
                    padding: EdgeInsets.all(16)),
                builder: (context, messages) {
                  if (messages.any((m) =>
                      m.receiverId == session.me.id && !m.isRead)) {
                    session.messageService
                        .markMessagesAsRead(widget.userId)
                        .catchError((_) {});
                  }
                  if (messages.isEmpty) {
                    return EmptyView(
                        icon: Icons.waving_hand_outlined,
                        title: context.t('Sohbeti başlat', 'Say hello'),
                        message: context.t(
                            'İlk mesajı aşağıdan yazabilirsin.',
                            'Write the first message below.'));
                  }
                  final list = messages.reversed.toList();
                  return ListView.builder(
                    reverse: true,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final m = list[i];
                      final older = i + 1 < list.length ? list[i + 1] : null;
                      final newDay = older == null ||
                          dateKey(older.timestamp) != dateKey(m.timestamp);
                      final mine = m.senderId == session.me.id;
                      return Column(children: [
                        if (newDay)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Text(fmtRelativeDay(context, m.timestamp),
                                style: txt(12.5, 700, c.textSecondary)),
                          ),
                        _Bubble(
                            message: m,
                            mine: mine,
                            joined: !newDay && older.senderId == m.senderId,
                            onLongPress: () => _messageMenu(m, mine)),
                      ]);
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        focusNode: _focus,
                        minLines: 1,
                        maxLines: 5,
                        maxLength: 2000,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        style: txt(16, 500, c.textPrimary),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: context.t('Mesaj yaz', 'Write a message'),
                          hintStyle: txt(16, 500, c.textTertiary),
                          filled: true,
                          fillColor: c.surface,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 14),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide(color: c.border)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide(color: c.border)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide(color: c.link, width: 1.8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      tooltip: context.t('Gönder', 'Send'),
                      onPressed: _send,
                      style: IconButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: Colors.white,
                          fixedSize: const Size(50, 50)),
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final MessageModel message;
  final bool mine;
  final bool joined;
  final VoidCallback onLongPress;
  const _Bubble(
      {required this.message,
      required this.mine,
      required this.joined,
      required this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    const r = Radius.circular(20);
    const small = Radius.circular(6);
    final meta = mine ? const Color(0xFFCBE6DC) : c.textSecondary;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(top: joined ? 3 : 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width.clamp(0, 760) * 0.76),
          child: Material(
            color: mine ? c.primary : c.surface,
            shape: RoundedRectangleBorder(
              side: mine ? BorderSide.none : BorderSide(color: c.border),
              borderRadius: BorderRadius.only(
                  topLeft: !mine && joined ? small : r,
                  topRight: mine && joined ? small : r,
                  bottomLeft: mine ? r : small,
                  bottomRight: mine ? small : r),
            ),
            child: InkWell(
              onLongPress: onLongPress,
              onSecondaryTap: onLongPress,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 10, 12, 8),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 10,
                  children: [
                    Text(message.content,
                        style: txt(15.5, 500,
                            mine ? Colors.white : c.textPrimary,
                            height: 1.4)),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(fmtTime(context, message.timestamp),
                          style: txt(11.5, 600, meta)),
                      if (mine) ...[
                        const SizedBox(width: 3),
                        Icon(
                            message.isRead
                                ? Icons.done_all_rounded
                                : Icons.check_rounded,
                            size: 14,
                            color: meta),
                      ],
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
