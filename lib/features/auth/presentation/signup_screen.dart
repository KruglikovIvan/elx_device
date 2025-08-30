import 'package:elx_device/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'ui/auth_theme.dart';
import 'widgets/auth_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool get _validNow {
    final emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(_emailCtrl.text.trim());
    final p = _passCtrl.text;
    final c = _confirmCtrl.text;
    return _nameCtrl.text.trim().isNotEmpty &&
        emailOk &&
        p.length >= 8 &&
        p == c;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      // TODO: sign up usecase
      // await ref.read(signUpUsecaseProvider).call(...);
      if (!mounted) return;
      context.go('/home'); // подставь свой маршрут
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка регистрации: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      children: [
        const AuthLogo(),
        const SizedBox(height: 24),

        const AuthHeader(
          title: 'Зарегистрироваться',
          subtitle: 'Заполните форму ниже, чтобы зарегистрироваться\nв системе',
        ),

        const SizedBox(height: 24),

        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Имя
              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                keyboardType: TextInputType.name,
                decoration: authInputDecoration('Имя'),
                style: const TextStyle(color: AuthColors.textPrimary),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Укажите имя' : null,
                onChanged: (_) => setState(() {}),
                enabled: !_submitting,
              ),
              const SizedBox(height: 14),

              // Email
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: authInputDecoration('Email'),
                style: const TextStyle(color: AuthColors.textPrimary),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
                  return ok ? null : 'Некорректный email';
                },
                onChanged: (_) => setState(() {}),
                enabled: !_submitting,
              ),
              const SizedBox(height: 14),

              // Пароль
              PasswordField(
                controller: _passCtrl,
                hint: 'Пароль',
                autofillHints: const [AutofillHints.newPassword],
                validator: (v) {
                  final t = v ?? '';
                  if (t.length < 8) return 'Минимум 8 символов';
                  return null;
                },
                enabled: !_submitting,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),

              // Подтверждение пароля
              PasswordField(
                controller: _confirmCtrl,
                hint: 'Повторите пароль',
                autofillHints: const [AutofillHints.newPassword],
                validator: (v) =>
                v == _passCtrl.text ? null : 'Пароли не совпадают',
                onSubmitted: (_) => _submit(),
                enabled: !_submitting,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Создать аккаунт
        FilledButton(
          onPressed: (!_submitting && _validNow) ? _submit : null,
          style: authPrimaryButtonStyle(),
          child: _submitting
              ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('СОЗДАТЬ АККАУНТ'),
        ),

        const SizedBox(height: 24),

        const AuthDivider(),

        const SizedBox(height: 16),



        // Google
        OutlinedButton(
          onPressed: () {/* Google sign up */},
          style: authGoogleButtonStyle(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 24, height: 24,
                  child: SvgPicture.asset('assets/icons/google_icon.svg')),
              const SizedBox(width: 8),
              const Text('Зарегистрироваться с помощью Google'),
            ],
          ),
        ),

        const Spacer(),

        // Нижняя ссылка "Войти"
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: AuthInlineLink(
            prefix: 'Есть учетная запись?',
            linkText: 'Войти',
            onTap: _submitting ? (){} : () {
              context.goNamed(AppRoute.login.name);
            },
          ),
        ),
      ],
    );
  }
}