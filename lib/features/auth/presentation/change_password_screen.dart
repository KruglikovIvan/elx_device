import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'ui/auth_theme.dart';
import 'widgets/auth_widgets.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool get _validNow =>
      _passCtrl.text.length >= 8 && _confirmCtrl.text == _passCtrl.text;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final newPass = _passCtrl.text.trim();
      // TODO: вызов usecase смены пароля
      // await ref.read(changePasswordProvider)(newPass);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль успешно изменён')),
      );
      context.go('/login'); // или другой маршрут по флоу
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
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
          title: 'Сменить пароль',
          subtitle: 'Создайте новый надёжный пароль, который вы\nранее не использовали',
        ),

        const SizedBox(height: 24),

        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Новый пароль
                PasswordField(
                  controller: _passCtrl,
                  hint: 'Новый пароль',
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) => (v != null && v.length >= 8) ? null : 'Минимум 8 символов',
                  enabled: !_submitting,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                // Подтвердить пароль
                PasswordField(
                  controller: _confirmCtrl,
                  hint: 'Подтвердить пароль',
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) => v == _passCtrl.text ? null : 'Пароли не совпадают',
                  onSubmitted: (_) => _submit(),
                  enabled: !_submitting,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),
        const Text(
          'Не менее 8 символов',
          style: TextStyle(
            color: AuthColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.4,
          ),
          textAlign: TextAlign.left,
        ),

        const Spacer(),

        FilledButton(
          onPressed: (!_submitting && _validNow) ? _submit : null,
          style: authPrimaryButtonStyle(),
          child: _submitting
              ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('ПОДТВЕРДИТЬ'),
        ),

        const SizedBox(height: 16),
      ],
    );
  }
}