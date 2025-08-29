import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF18171C);
    const inputFillColor = Color(0xFF242327);
    const hintColor = Color(0xFFF8F8F8);
    const dividerColor = Color(0xFFF8F8F8);
    const brandColor = Color(0xFFB0CB1F);
    const hPad = 24.0;

    final theme = Theme.of(context);

    InputDecoration deco(String hintText, {bool isPassword = false}) {
      return InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: hintColor),
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: hPad),
              sliver: SliverFillRemaining(
                hasScrollBody: false, // прилипает к низу, но скроллится при нехватке места
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    // Лого
                    Center(
                      child: SvgPicture.asset(
                        'assets/images/logo_elx_full.svg',
                        height: 56,
                        fit: BoxFit.contain,
                        semanticsLabel: 'ELX-DEVICE',
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Заголовок
                    const Text(
                      'Войти',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Авторизуйтесь, чтобы продолжить пользоваться\nумным домом',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Email
                    TextField(
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username, AutofillHints.email],
                      decoration: deco('Email'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 16),

                    // Пароль
                    _PasswordField(deco: deco('Пароль', isPassword: true)),
                    const SizedBox(height: 20),

                    // Кнопка Войти
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () {/* submit */},
                        style: FilledButton.styleFrom(
                          backgroundColor: brandColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        child: const Text('ВОЙТИ'),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Разделитель "или"
                    Row(
                      children: const [
                        Expanded(child: Divider(color: dividerColor, thickness: 1)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('или', style: TextStyle(color: Colors.white54)),
                        ),
                        Expanded(child: Divider(color: dividerColor, thickness: 1)),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Google auth кнопка
                    SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () {/* sign in with Google */},
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Иконку можно взять как svg/png ассет
                            SizedBox(width: 24, height: 24, child: SvgPicture.asset(
                              'assets/icons/google_icon.svg',
                              fit: BoxFit.contain,
                              semanticsLabel: 'ELX-DEVICE',
                            )),
                            const SizedBox(width: 4),
                            const Text(
                              'Войти с помощью Google',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Нижняя ссылка
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Center(
                        child: Wrap(
                          spacing: 4,
                          children: [
                            const Text('Нет учетной записи?', style: TextStyle(color: Colors.white70)),
                            GestureDetector(
                              onTap: () {/* go to sign up */},
                              child: const Text(
                                'Зарегистрироваться',
                                style: TextStyle(color: brandColor, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.deco});
  final InputDecoration deco;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: _obscure,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      decoration: widget.deco.copyWith(
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
        ),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }
}