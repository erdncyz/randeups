import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../services/app_exception.dart';
import '../ui/kit.dart';
import 'auth_layout.dart';
import 'register_screen.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

String? validateEmail(BuildContext context, String v) =>
    _emailPattern.hasMatch(v.trim())
        ? null
        : context.t(
            'Geçerli bir e-posta adresi gir.', 'Enter a valid email address.');

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await context
          .read<Session>()
          .auth
          .signInWithEmailAndPassword(_email.text, _password.text);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    final auth = context.read<Session>().auth;
    final sent = await showSheet<bool>(context,
        title: context.t('Şifreni sıfırla', 'Reset your password'),
        builder: (_) => _ResetForm(
            initialEmail: _email.text, onSubmit: auth.resetPassword));
    if (sent == true && mounted) {
      context.toast(context.t(
          'Bu e-posta kayıtlıysa sıfırlama bağlantısı gönderildi.',
          'If that email is registered, a reset link is on its way.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AuthLayout(
      showBack: ModalRoute.canPopOf(context) ?? false,
      children: [
        if (!context.isWide) ...[
          const Align(alignment: Alignment.centerLeft, child: BrandMark(size: 44)),
          const SizedBox(height: 24),
        ],
        Text(context.t('Tekrar hoş geldin', 'Welcome back'),
            style: txt(30, 800, c.textPrimary, spacing: -0.8, height: 1.15)),
        const SizedBox(height: 6),
        Text(
            context.t('Randevularını görmek için giriş yap.',
                'Sign in to see your appointments.'),
            style: txt(15.5, 500, c.textSecondary)),
        const SizedBox(height: 28),
        AutofillGroup(
          child: Form(
            key: _form,
            child: Column(children: [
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
                icon: Icons.lock_outline_rounded,
                password: true,
                action: TextInputAction.done,
                autofill: const [AutofillHints.password],
                onSubmitted: (_) => _login(),
                validator: (v) => v.isEmpty
                    ? context.t('Şifreni gir.', 'Enter your password.')
                    : null,
              ),
            ]),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _forgot,
            child: Text(context.t('Şifremi unuttum', 'Forgot password'),
                style: txt(14, 700, c.link)),
          ),
        ),
        const SizedBox(height: 8),
        AppButton(context.t('Giriş yap', 'Sign in'),
            loading: _busy, onPressed: _login),
        const SocialSignIn(),
        const SizedBox(height: 20),
        SwitchAuthLink(
          question: context.t('Hesabın yok mu?', 'New here?'),
          action: context.t('Hesap oluştur', 'Create account'),
          onTap: () => context.push(const RegisterScreen()),
        ),
      ],
    );
  }
}

class SwitchAuthLink extends StatelessWidget {
  final String question;
  final String action;
  final VoidCallback onTap;
  const SwitchAuthLink(
      {super.key,
      required this.question,
      required this.action,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(question, style: txt(15, 500, context.c.textSecondary)),
          TextButton(
              onPressed: onTap,
              child: Text(action, style: txt(15, 700, context.c.link))),
        ],
      );
}

class SocialSignIn extends StatefulWidget {
  const SocialSignIn({super.key});

  @override
  State<SocialSignIn> createState() => _SocialSignInState();
}

class _SocialSignInState extends State<SocialSignIn> {
  String? _busy;

  Future<void> _run(String id, Future<void> Function() signIn) async {
    if (_busy != null) return;
    setState(() => _busy = id);
    try {
      await signIn();
    } on CancelledException {
      // Kullanıcı vazgeçti.
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final auth = context.read<Session>().auth;
    final apple = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(children: [
          Expanded(child: Divider(color: c.border)),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(context.t('veya', 'or'),
                  style: txt(13, 600, c.textSecondary))),
          Expanded(child: Divider(color: c.border)),
        ]),
      ),
      AppButton(context.t('Google ile devam et', 'Continue with Google'),
          kind: ButtonKind.outline,
          loading: _busy == 'google',
          leading: SvgPicture.asset('assets/icons/google_icon.svg',
              width: 20, height: 20),
          onPressed: () => _run('google', auth.signInWithGoogle)),
      if (apple) ...[
        const SizedBox(height: 12),
        AppButton(context.t('Apple ile devam et', 'Continue with Apple'),
            kind: ButtonKind.outline,
            icon: Icons.apple,
            loading: _busy == 'apple',
            onPressed: () => _run('apple', auth.signInWithApple)),
      ],
    ]);
  }
}

class _ResetForm extends StatefulWidget {
  final String initialEmail;
  final Future<void> Function(String) onSubmit;
  const _ResetForm({required this.initialEmail, required this.onSubmit});

  @override
  State<_ResetForm> createState() => _ResetFormState();
}

class _ResetFormState extends State<_ResetForm> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_email.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e is AppException ? context.t(e.tr, e.en) : '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
                context.t('E-postana yeni şifre belirleyebileceğin bir bağlantı gönderelim.',
                    "We'll email you a link to set a new password."),
                style: txt(15, 500, context.c.textSecondary, height: 1.5)),
            const SizedBox(height: 18),
            AppField(
              controller: _email,
              label: context.t('E-posta', 'Email'),
              icon: Icons.mail_outline_rounded,
              keyboard: TextInputType.emailAddress,
              action: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              validator: (v) => validateEmail(context, v),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: txt(13, 600, context.c.error)),
            ],
            const SizedBox(height: 20),
            AppButton(context.t('Bağlantı gönder', 'Send link'),
                loading: _busy, onPressed: _submit),
          ],
        ),
      );
}
