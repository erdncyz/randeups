import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../providers/session.dart';
import '../providers/theme_provider.dart';
import '../ui/kit.dart';
import 'about_screen.dart';
import 'account_setup_screen.dart';
import 'appointment_settings_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'privacy_settings_screen.dart';
import 'services_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<Session>().auth;
    final nav = Navigator.of(context);
    final ok = await confirm(context,
        title: context.t('Çıkış yapılsın mı?', 'Sign out?'),
        message: context.t('Tekrar girmek için giriş bilgilerin gerekir.',
            "You'll need your sign-in details to come back."),
        action: context.t('Çıkış yap', 'Sign out'),
        danger: false);
    if (!ok) return;
    nav.popUntil((r) => r.isFirst);
    await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final theme = context.watch<ThemeProvider>();
    final language = context.watch<LanguageProvider>();
    final me = session.me;
    return AppPage(
      title: context.t('Ayarlar', 'Settings'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          SectionTitle(context.t('Hesap', 'Account')),
          TileGroup(children: [
            AppTile(
                icon: Icons.person_outline_rounded,
                title: context.t('Profili düzenle', 'Edit profile'),
                subtitle: me.email,
                onTap: () => context.push(const EditProfileScreen())),
            if (me.isBusiness)
              AppTile(
                  icon: Icons.list_alt_rounded,
                  title: context.t('Hizmetler', 'Services'),
                  onTap: () => context.push(const ServicesScreen()))
            else
              AppTile(
                  icon: Icons.storefront_outlined,
                  title: context.t('İşletme hesabına geç', 'Switch to business'),
                  onTap: () =>
                      context.push(const AccountSetupScreen(upgrade: true))),
            AppTile(
                icon: Icons.schedule_rounded,
                title: context.t('Müsaitlik', 'Availability'),
                onTap: () => context.push(const AppointmentSettingsScreen())),
            AppTile(
                icon: Icons.lock_outline_rounded,
                title: context.t('Gizlilik', 'Privacy'),
                onTap: () => context.push(const PrivacySettingsScreen())),
          ]),
          SectionTitle(context.t('Görünüm', 'Appearance')),
          Segmented(
              options: {
                'system': context.t('Sistem', 'System'),
                'light': context.t('Açık', 'Light'),
                'dark': context.t('Koyu', 'Dark'),
              },
              value: theme.useSystemTheme
                  ? 'system'
                  : theme.isDarkMode
                      ? 'dark'
                      : 'light',
              onChanged: (v) async {
                if (v == 'system') {
                  await theme.setUseSystemTheme(true);
                } else {
                  await theme.setUseSystemTheme(false);
                  if (theme.isDarkMode != (v == 'dark')) {
                    await theme.toggleTheme();
                  }
                }
              }),
          SectionTitle(context.t('Dil', 'Language')),
          Segmented(
              options: {
                'system': context.t('Sistem', 'System'),
                'tr': 'Türkçe',
                'en': 'English',
              },
              value: language.useSystemLanguage
                  ? 'system'
                  : language.currentLanguage,
              onChanged: (v) => v == 'system'
                  ? language.setUseSystemLanguage(true)
                  : language.setLanguage(v)),
          SectionTitle(context.t('Destek', 'Support')),
          TileGroup(children: [
            AppTile(
                icon: Icons.help_outline_rounded,
                title: context.t('Yardım', 'Help'),
                onTap: () => context.push(const HelpScreen())),
            AppTile(
                icon: Icons.info_outline_rounded,
                title: context.t('Hakkında', 'About'),
                onTap: () => context.push(const AboutScreen())),
          ]),
          const SizedBox(height: 28),
          AppButton(context.t('Çıkış yap', 'Sign out'),
              kind: ButtonKind.outline, onPressed: () => _signOut(context)),
          const SizedBox(height: 10),
          TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () => showSheet<void>(context,
                  title: context.t('Hesabını sil', 'Delete your account'),
                  builder: (_) => const _DeleteForm()),
              child: Text(context.t('Hesabımı sil', 'Delete my account'),
                  style: txt(14.5, 700, context.c.error))),
        ],
      ),
    );
  }
}

class _DeleteForm extends StatefulWidget {
  const _DeleteForm();
  @override
  State<_DeleteForm> createState() => _DeleteFormState();
}

class _DeleteFormState extends State<_DeleteForm> {
  final _password = TextEditingController();
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final nav = Navigator.of(context);
    try {
      await context
          .read<Session>().deleteAccount(password: _password.text);
      nav.popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final needsPassword = context.read<Session>().auth.isPasswordAccount;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
          context.t(
              'Profilin ve giriş bilgilerin kalıcı olarak silinir, ileri tarihli randevuların iptal edilir. Bu işlem geri alınamaz.',
              "Your profile and sign-in are permanently deleted and upcoming appointments are cancelled. This can't be undone."),
          style: txt(15, 500, c.textSecondary, height: 1.5)),
      const SizedBox(height: 20),
      if (needsPassword) ...[
        AppField(
            controller: _password,
            label: context.t('Şifreni gir', 'Enter your password'),
            password: true,
            action: TextInputAction.done,
            onChanged: (_) => setState(() {})),
        const SizedBox(height: 16),
      ],
      if (_error != null) ...[
        Text(context.errorText(_error!), style: txt(14, 600, c.error)),
        const SizedBox(height: 16),
      ],
      AppButton(context.t('Hesabımı kalıcı olarak sil', 'Permanently delete'),
          kind: ButtonKind.danger,
          loading: _busy,
          onPressed:
              needsPassword && _password.text.isEmpty ? null : _delete),
      const SizedBox(height: 10),
      AppButton(context.t('Vazgeç', 'Cancel'),
          kind: ButtonKind.outline,
          onPressed: _busy ? null : () => Navigator.pop(context)),
    ]);
  }
}
