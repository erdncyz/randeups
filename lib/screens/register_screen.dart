import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/kit.dart';
import 'about_screen.dart';
import 'account_form.dart';
import 'auth_layout.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _details = AccountDetails();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _agreed = false;
  bool _agreeError = false;
  bool _busy = false;

  @override
  void dispose() {
    _details.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_busy) return;
    final valid = _form.currentState!.validate();
    setState(() => _agreeError = !_agreed);
    if (!valid || !_agreed) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await context.read<Session>().auth.registerWithEmailAndPassword(
            _email.text,
            _password.text,
            _details.name.text.trim(),
            accountType: _details.type,
            business: _details.business,
            language: context.lang,
          );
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
      showBack: ModalRoute.canPopOf(context) ?? false,
      children: [
        Text(context.t('Hesap oluştur', 'Create account'),
            style: txt(30, 800, c.textPrimary, spacing: -0.8, height: 1.15)),
        const SizedBox(height: 6),
        Text(
            context.t('Randeups\'ı nasıl kullanacaksın?',
                'How will you use Randeups?'),
            style: txt(15.5, 500, c.textSecondary)),
        const SizedBox(height: 20),
        AccountTypePicker(
            value: _details.type,
            onChanged: (v) => setState(() => _details.type = v)),
        const SizedBox(height: 24),
        AutofillGroup(
          child: Form(
            key: _form,
            child: Column(children: [
              AccountFields(
                  details: _details, onChanged: () => setState(() {})),
              const SizedBox(height: 16),
              AppField(
                controller: _email,
                label: context.t('E-posta', 'Email'),
                hint: 'ornek@eposta.com',
                icon: Icons.mail_outline_rounded,
                keyboard: TextInputType.emailAddress,
                autofill: const [AutofillHints.email],
                validator: (v) => validateEmail(context, v),
              ),
              const SizedBox(height: 16),
              AppField(
                controller: _password,
                label: context.t('Şifre', 'Password'),
                hint: context.t('En az 6 karakter', 'At least 6 characters'),
                icon: Icons.lock_outline_rounded,
                password: true,
                action: TextInputAction.done,
                autofill: const [AutofillHints.newPassword],
                onSubmitted: (_) => _register(),
                validator: (v) => v.length < 6
                    ? context.t('Şifre en az 6 karakter olmalı.',
                        'Use at least 6 characters.')
                    : null,
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        MergeSemantics(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() {
              _agreed = !_agreed;
              _agreeError = false;
            }),
            child: Row(children: [
              Checkbox(
                  value: _agreed,
                  activeColor: c.primary,
                  isError: _agreeError,
                  onChanged: (v) => setState(() {
                        _agreed = v ?? false;
                        _agreeError = false;
                      })),
              Expanded(
                  child: Text(
                      context.t(
                          'Verilerimin nasıl kullanıldığını ve kullanım kurallarını kabul ediyorum.',
                          'I accept how my data is used and the fair use rules.'),
                      style: txt(13.5, 500,
                          _agreeError ? c.error : c.textSecondary))),
            ]),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 36),
            child: TextButton(
                onPressed: () => showLegal(context),
                child: Text(context.t('Oku', 'Read'),
                    style: txt(13.5, 700, c.link))),
          ),
        ),
        const SizedBox(height: 8),
        AppButton(context.t('Hesap oluştur', 'Create account'),
            loading: _busy, onPressed: _register),
        const SocialSignIn(),
        const SizedBox(height: 20),
        SwitchAuthLink(
          question: context.t('Zaten hesabın var mı?', 'Already registered?'),
          action: context.t('Giriş yap', 'Sign in'),
          onTap: () => Navigator.maybePop(context),
        ),
      ],
    );
  }
}
