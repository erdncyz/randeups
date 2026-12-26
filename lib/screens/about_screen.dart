import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'auth_layout.dart';
import 'help_screen.dart' show supportEmail;

/// pubspec.yaml ile aynı tutulmalı.
const appVersion = '1.1.0';

/// Uygulamanın verilerle ne yaptığının düz özeti. Hukuki metin değildir.
void showLegal(BuildContext context) {
  final items = [
    (
      context.t('Ne saklanır?', 'What is stored?'),
      context.t(
          'Adın, e-postan, profil bilgilerin, randevuların, mesajların ve takip listen Google Firebase üzerinde saklanır.',
          'Your name, email, profile details, appointments, messages and follow list are stored on Google Firebase.')
    ),
    (
      context.t('Kimler görür?', 'Who can see it?'),
      context.t(
          'Profilin diğer üyelere açıktır; Gizlilik ayarından gizli hesaba geçebilirsin. Uygulama randevularını ve mesajlarını yalnızca ilgili kişilere gösterir.',
          'Your profile is visible to other members; you can switch to a private account in Privacy. The app shows appointments and messages only to the people involved.')
    ),
    (
      context.t('Nasıl silerim?', 'How do I delete it?'),
      context.t(
          'Ayarlar’dan hesabını sildiğinde profilin ve giriş bilgilerin silinir. Başkalarıyla olan mesaj ve randevu kayıtlarının silinmesi için $supportEmail adresine yaz.',
          'Deleting your account in Settings removes your profile and sign-in. To have shared messages and appointments removed too, write to $supportEmail.')
    ),
    (
      context.t('Beklenen kullanım', 'Fair use'),
      context.t(
          'Gelemeyeceğin randevuyu iptal et, başkalarını rahatsız etme. Rahatsız eden hesapları profilinden şikâyet edebilirsin.',
          "Cancel appointments you can't make and don't harass others. You can report an account from its profile.")
    ),
  ];
  showSheet<void>(context,
      title: context.t('Verilerin ve kullanım', 'Your data and fair use'),
      builder: (s) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (title, body) in items) ...[
                Text(title, style: txt(16, 700, s.c.textPrimary)),
                const SizedBox(height: 4),
                Text(body,
                    style: txt(15, 500, s.c.textSecondary, height: 1.55)),
                const SizedBox(height: 18),
              ],
            ],
          ));
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppPage(
      title: context.t('Hakkında', 'About'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
        children: [
          const Center(child: Wordmark()),
          const SizedBox(height: 14),
          Text(context.t('Sürüm $appVersion', 'Version $appVersion'),
              textAlign: TextAlign.center,
              style: txt(14, 500, c.textSecondary)),
          const SizedBox(height: 32),
          TileGroup(children: [
            AppTile(
                icon: Icons.shield_outlined,
                title:
                    context.t('Verilerin ve kullanım', 'Your data and fair use'),
                onTap: () => showLegal(context)),
            AppTile(
                icon: Icons.description_outlined,
                title: context.t('Açık kaynak lisansları', 'Open source licences'),
                onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Randeups',
                    applicationVersion: appVersion)),
          ]),
        ],
      ),
    );
  }
}
