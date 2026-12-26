import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/kit.dart';
import 'auth_layout.dart';

/// 5 günlük süre dolduğunda e-posta doğrulanana kadar gösterilir.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _checking = false;
  bool _sending = false;

  Future<void> _check() async {
    final session = context.read<Session>();
    setState(() => _checking = true);
    try {
      final ok = await session.auth.refreshEmailVerified();
      if (!mounted) return;
      if (ok) {
        session.refresh();
      } else {
        context.toast(
            context.t('Henüz doğrulanmamış. Bağlantıya tıkladıktan sonra dene.',
                'Not verified yet. Click the link first, then try again.'),
            error: true);
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    try {
      await context.read<Session>().auth.sendEmailVerification();
      if (mounted) {
        context.toast(context.t(
            'Doğrulama e-postası gönderildi.', 'Verification email sent.'));
      }
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final auth = context.read<Session>().auth;
    return AuthLayout(children: [
      Icon(Icons.mark_email_unread_outlined, size: 48, color: c.link),
      const SizedBox(height: 20),
      Text(context.t('E-postanı doğrula', 'Verify your email'),
          textAlign: TextAlign.center,
          style: txt(28, 800, c.textPrimary, spacing: -0.7)),
      const SizedBox(height: 8),
      Text(
          context.t(
              '${auth.currentUser?.email} adresine gönderdiğimiz bağlantıya tıkla, sonra buraya dön.',
              'Click the link we sent to ${auth.currentUser?.email}, then come back here.'),
          textAlign: TextAlign.center,
          style: txt(15.5, 500, c.textSecondary, height: 1.5)),
      const SizedBox(height: 28),
      AppButton(context.t('Doğruladım', "I've verified it"),
          loading: _checking, onPressed: _check),
      const SizedBox(height: 12),
      AppButton(context.t('E-postayı tekrar gönder', 'Resend email'),
          kind: ButtonKind.outline, loading: _sending, onPressed: _resend),
      const SizedBox(height: 8),
      TextButton(
          onPressed: auth.signOut,
          child: Text(context.t('Çıkış yap', 'Sign out'),
              style: txt(14, 700, c.textSecondary))),
    ]);
  }
}
