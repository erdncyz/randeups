import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ui/kit.dart';

const supportEmail = 'randevups@gmail.com';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Future<void> _mail(BuildContext context) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri(
          scheme: 'mailto', path: supportEmail, query: 'subject=Randeups'));
    } catch (_) {}
    if (!ok) {
      await Clipboard.setData(const ClipboardData(text: supportEmail));
      if (context.mounted) {
        context.toast(context.t(
            'E-posta uygulaması bulunamadı, adres kopyalandı.',
            'No email app found, so the address was copied.'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final faq = [
      (
        context.t('Nasıl randevu alırım?', 'How do I book?'),
        context.t(
            'Keşfet’te kişiyi veya işletmeyi bul, “Randevu al”a dokun, gün ve boş bir saat seç. Karşı taraf onaylayınca bildirim alırsın.',
            'Find a person or business in Discover, tap Book, then pick a day and an open time. You get a notification once they confirm.')
      ),
      (
        context.t('Bir randevuyu nasıl iptal ederim?',
            'How do I cancel an appointment?'),
        context.t(
            'Randevular’dan randevuyu aç ve en alttaki iptal düğmesini kullan. Karşı tarafa bildirim gider.',
            'Open it from Bookings and use the cancel button at the bottom. The other person is notified.')
      ),
      (
        context.t('Bazı saatler neden seçilemiyor?',
            "Why can't I pick some times?"),
        context.t(
            'Üstü çizili saatler doludur, kapatılmıştır veya çok yakındır. Başka bir gün dene.',
            'Crossed-out times are taken, closed or too soon. Try another day.')
      ),
      (
        context.t('İşletme hesabına nasıl geçerim?',
            'How do I switch to a business account?'),
        context.t(
            'Ayarlar’da “İşletme hesabına geç”i seç. Randevuların, mesajların ve takipçilerin korunur.',
            'Choose Switch to business in Settings. Your appointments, messages and followers are kept.')
      ),
      (
        context.t('Bir günü nasıl kapatırım?', 'How do I close a day?'),
        context.t(
            'Takvimde günü seçip “Günü randevuya kapat”ı aç. Yalnızca belirli saatleri de kapatabilirsin.',
            'Select the day in Calendar and turn on Close this day. You can also block single times.')
      ),
    ];
    return AppPage(
      title: context.t('Yardım', 'Help'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          TileGroup(children: [
            for (final (q, a) in faq)
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    iconColor: c.link,
                    collapsedIconColor: c.textTertiary,
                    title: Text(q, style: txt(15.5, 700, c.textPrimary)),
                    children: [
                      Text(a,
                          style: txt(15, 500, c.textSecondary, height: 1.55))
                    ]),
              ),
          ]),
          SectionTitle(
              context.t('Cevabını bulamadın mı?', "Didn't find an answer?")),
          TileGroup(children: [
            AppTile(
                icon: Icons.mail_outline_rounded,
                title: context.t('Bize yaz', 'Email us'),
                subtitle: supportEmail,
                onTap: () => _mail(context)),
          ]),
        ],
      ),
    );
  }
}
