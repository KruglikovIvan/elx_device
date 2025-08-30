import 'package:elx_device/app/router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'ui/auth_theme.dart';
import 'widgets/auth_widgets.dart';

class RecoverPasswordScreen extends StatefulWidget {
  const RecoverPasswordScreen({super.key});

  @override
  State<RecoverPasswordScreen> createState() => _RecoverPasswordScreenState();
}

class _RecoverPasswordScreenState extends State<RecoverPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _submitting = false;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  bool get _emailValid => _emailRe.hasMatch(_emailCtrl.text.trim());

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      // TODO: вызов usecase: отправить письмо на _emailCtrl.text.trim()
      // await ref.read(sendRecoveryEmailProvider)(_emailCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ссылка для восстановления отправлена')),
      );
      context.goNamed(AppRoute.login.name);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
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
          title: 'Восстановить пароль',
          subtitle: 'Забыли свой пароль? Не волнуйтесь, введите свой\nадрес электронной почты, чтобы сбросить текущий\nпароль.',
        ),

        const SizedBox(height: 24),

        Form(
          key: _formKey,
          child: AutofillGroup(
            child: TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              decoration: authInputDecoration('Email'),
              style: const TextStyle(color: AuthColors.textPrimary),
              validator: (v) => _emailValid ? null : 'Некорректный email',
              onChanged: (_) => setState(() {}),
              onFieldSubmitted: (_) => _submit(),
            ),
          ),
        ),

        const Spacer(),

        FilledButton(
          onPressed: (!_submitting && _emailValid) ? _submit : null,
          style: authPrimaryButtonStyle(),
          child: _submitting
              ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('ОТПРАВИТЬ ССЫЛКУ НА ВОССТАНОВЛЕНИЕ'),
        ),

        const SizedBox(height: 16),

        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: AuthInlineLink(
            prefix: 'Нет учетной записи?',
            linkText: 'Зарегистрироваться',
            onTap: () {
              context.goNamed(AppRoute.signup.name);
            },
          ),
        ),
      ],
    );
  }
}