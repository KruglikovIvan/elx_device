import 'package:elx_device/app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import '../data/debug_auth_providers.dart';
import 'ui/auth_theme.dart';
import 'widgets/auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailCtrl = TextEditingController();
  final passCtrl  = TextEditingController();

  final _emailFocus = FocusNode();
  final _passFocus  = FocusNode();

  bool _submitting = false;
  bool _submitted  = false;

  @override
  void initState() {
    super.initState();
    emailCtrl.addListener(_recompute);
    passCtrl.addListener(_recompute);
    _emailFocus.addListener(() => setState(() {}));
    _passFocus.addListener(() => setState(() {}));
  }

  void _recompute() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    emailCtrl.removeListener(_recompute);
    passCtrl.removeListener(_recompute);
    emailCtrl.dispose();
    passCtrl.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  bool get _emailValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(emailCtrl.text.trim());

  bool get _validNow {
    final passOk = passCtrl.text.isNotEmpty;
    return _emailValid && passOk;
  }

  bool _shouldShowError({required bool hasFocus, required String text}) {
    if (_submitted) return true;
    if (hasFocus) return false;
    return text.trim().isNotEmpty;
  }

  String? _emailValidator(String? _) {
    final show = _shouldShowError(hasFocus: _emailFocus.hasFocus, text: emailCtrl.text);
    if (!show) return null;
    return _emailValid ? null : 'Некорректный email';
  }

  String? _passValidator(String? v) {
    final show = _shouldShowError(hasFocus: _passFocus.hasFocus, text: passCtrl.text);
    if (!show) return null;
    return (v != null && v.isNotEmpty) ? null : 'Введите пароль';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    //if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      final ok = await ref.read(debugAuthRepoProvider).signIn(
        login: emailCtrl.text.trim(),
        password: passCtrl.text,
      );

      if (!mounted) return;
      if (ok) {
        ref.read(authStateProvider.notifier).state = true;
        context.goNamed(AppRoute.home.name);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Неверные логин или пароль')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Не удалось войти: $e')));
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
          title: 'Войти',
          subtitle: 'Авторизуйтесь, чтобы продолжить пользоваться\nумным домом',
        ),

        const SizedBox(height: 24),

        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.always,
          child: AutofillGroup(
            child: Column(
              children: [
                TextFormField(
                  controller: emailCtrl,
                  focusNode: _emailFocus,
                  enabled: !_submitting,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username, AutofillHints.email],
                  decoration: authInputDecoration('Email'),
                  style: const TextStyle(color: AuthColors.textPrimary),
                  //validator: _emailValidator,
                  onFieldSubmitted: (_) => _passFocus.requestFocus(),
                ),
                const SizedBox(height: 16),

                PasswordField(
                  controller: passCtrl,
                  hint: 'Пароль',
                  enabled: !_submitting,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                  //validator: _passValidator,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        FilledButton(
          onPressed: _submit,//(!_submitting && _validNow) ? _submit : null,
          style: authPrimaryButtonStyle(),
          child: _submitting
              ? const SizedBox(
            width: 22, height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('ВОЙТИ'),
        ),

        const SizedBox(height: 30),
        const AuthDivider(),

        const SizedBox(height: 30),
        OutlinedButton(
          onPressed: _submitting ? null : () {/* sign in with Google */},
          style: authGoogleButtonStyle(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 24, height: 24,
                  child: SvgPicture.asset('assets/icons/google_icon.svg')),
              const SizedBox(width: 8),
              const Text('Войти с помощью Google'),
            ],
          ),
        ),

        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: AuthInlineLink(
            prefix: 'Нет учетной записи?',
            linkText: 'Зарегистрироваться',
            onTap: _submitting ? () {} : () {
              context.goNamed(AppRoute.signup.name);
            },
          ),
        ),
      ],
    );
  }
}