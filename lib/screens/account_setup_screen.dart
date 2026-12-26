import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/kit.dart';
import 'account_form.dart';
import 'auth_layout.dart';

/// Sosyal girişten sonra hesap türünü seçtirir; ayarlardan işletmeye geçişte de
/// kullanılır ([upgrade]).
class AccountSetupScreen extends StatefulWidget {
  final bool upgrade;
  const AccountSetupScreen({super.key, this.upgrade = false});

  @override
  State<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<AccountSetupScreen> {
  final _form = GlobalKey<FormState>();
  late final _details =
      AccountDetails(type: widget.upgrade ? 'business' : 'personal');
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final me = context.read<Session>().me;
    _details.name.text = me.displayName;
    _details.phone.text = me.phone;
    _details.address.text = me.address;
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<Session>().auth.completeAccountSetup(
            displayName: _details.name.text.trim(),
            accountType: _details.type,
            business: _details.business,
          );
      if (widget.upgrade && mounted) {
        context.toast(context.t('İşletme hesabın hazır.',
            'Your business account is ready.'));
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AuthLayout(
      showBack: widget.upgrade,
      children: [
        Text(
            widget.upgrade
                ? context.t('İşletme hesabına geç', 'Switch to business')
                : context.t('Hesabını tamamla', 'Finish setting up'),
            style: txt(30, 800, c.textPrimary, spacing: -0.8, height: 1.15)),
        const SizedBox(height: 6),
        Text(
            widget.upgrade
                ? context.t(
                    'Randevuların, takipçilerin ve mesajların aynen kalır.',
                    'Your appointments, followers and messages stay as they are.')
                : context.t('Bunu bir kez soruyoruz.', "We'll only ask once."),
            style: txt(15.5, 500, c.textSecondary)),
        const SizedBox(height: 24),
        if (!widget.upgrade) ...[
          AccountTypePicker(
              value: _details.type,
              onChanged: (v) => setState(() => _details.type = v)),
          const SizedBox(height: 24),
        ],
        Form(
            key: _form,
            child: AccountFields(
                details: _details, onChanged: () => setState(() {}))),
        const SizedBox(height: 28),
        AppButton(
            widget.upgrade
                ? context.t('İşletme hesabına geç', 'Switch to business')
                : context.t('Devam et', 'Continue'),
            loading: _busy,
            onPressed: _save),
        if (!widget.upgrade) ...[
          const SizedBox(height: 10),
          TextButton(
              onPressed: context.read<Session>().auth.signOut,
              child: Text(context.t('Çıkış yap', 'Sign out'),
                  style: txt(14, 700, c.textSecondary))),
        ],
      ],
    );
  }
}
