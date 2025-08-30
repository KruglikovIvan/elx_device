import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'ui/auth_theme.dart';
import 'widgets/auth_widgets.dart';

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({
    super.key,
    this.email,
    this.codeLength = 6,
    this.resendSeconds = 60,
  });

  final String? email;
  final int codeLength;
  final int resendSeconds;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();

  bool _submitting = false;
  late int _left;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _left = widget.resendSeconds;
    _startTimer();
    _codeCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _t?.cancel();
    _left = widget.resendSeconds;
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left == 0) {
        t.cancel();
        setState(() {});
      } else {
        setState(() => _left--);
      }
    });
  }

  bool get _isValid => _codeCtrl.text.trim().length == widget.codeLength;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final code = _codeCtrl.text.trim();
      // TODO: verify usecase: await ref.read(verifyCodeProvider)(email: widget.email, code: code);
      if (!mounted) return;
      context.go('/home'); // подставь нужный маршрут
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось подтвердить код: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resend() async {
    if (_left > 0) return;
    // TODO: resend usecase: await ref.read(resendCodeProvider)(email: widget.email);
    _startTimer();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Код отправлен повторно')));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      children: [
        const AuthLogo(),
        const SizedBox(height: 24),

        AuthHeader(
          title: 'Код подтверждения',
          subtitle: widget.email == null
              ? 'На ваш электронный адрес был отправлен код\nподтверждения'
              : 'Мы отправили код на ${widget.email}',
        ),

        const SizedBox(height: 24),

        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: TextFormField(
            controller: _codeCtrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: widget.codeLength,
            buildCounter: (_, {int? currentLength, bool? isFocused, int? maxLength}) =>
                const SizedBox.shrink(),
            decoration: authInputDecoration('Ввести код'),
            style: const TextStyle(color: AuthColors.textPrimary, letterSpacing: 2),
            validator: (_) => _isValid ? null : 'Введите ${widget.codeLength}-значный код',
            onFieldSubmitted: (_) => _submit(),
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            TextButton(
              onPressed: (_left == 0 && !_submitting) ? _resend : null,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(
                style: TextStyle(
                  color: AuthColors.textPrimary,
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  letterSpacing: 0.4,
                ),
                _left == 0
                    ? 'Отправить повторно'
                    : 'Отправить повторно через $_left c',
                semanticsLabel: _left == 0
                    ? 'Отправить код повторно'
                    : 'Отправить код повторно через $_left секунд',
              ),
            ),
          ],
        ),

        const Spacer(),

        FilledButton(
          onPressed: (!_submitting && _isValid) ? _submit : null,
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