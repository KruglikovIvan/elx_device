import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../ui/auth_theme.dart';

/// Layout of all auth screens: Safe Area + scroll + Fill Remaining
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.children,
    this.top = 80,
    this.bottom = 24,
    this.overlayStyle = SystemUiOverlayStyle.light, // by default light icons
    this.background, // custom background widget (e.g. SVG)
  });

  final List<Widget> children;
  final double top;
  final double bottom;
  final SystemUiOverlayStyle overlayStyle;
  final Widget? background;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: AuthColors.bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (background != null) background!,
            SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(padding: EdgeInsets.only(top: top)),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: AuthDims.hPad),
                    sliver: SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                  SliverPadding(padding: EdgeInsets.only(bottom: bottom)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SvgPicture.asset(
        'assets/images/logo_elx_full.svg',
        height: 50,
        fit: BoxFit.contain,
        semanticsLabel: 'ELX-DEVICE',
      ),
    );
  }
}

/// Password field with an eye
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.hint,
    this.onSubmitted,
    this.autofillHints = const [AutofillHints.password],
    this.validator,
    this.enabled = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;
  final List<String> autofillHints;
  final String? Function(String?)? validator;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      autofillHints: widget.autofillHints,
      decoration: authInputDecoration(widget.hint).copyWith(
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
              color: AuthColors.hint),
          tooltip: _obscure ? 'Показать пароль' : 'Скрыть пароль',
        ),
      ),
      style: const TextStyle(color: AuthColors.textPrimary),
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      onChanged: widget.onChanged,
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, this.label = 'или'});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AuthColors.divider.withValues(alpha: 0.6), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: TextStyle(
            color: AuthColors.divider.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 0,
          )),
        ),
        Expanded(child: Divider(color: AuthColors.divider, thickness: 1)),
      ],
    );
  }
}

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.titleSemantics,
    this.subtitleSemantics,
    this.bottomSpacing = 24,
  });

  final String title;
  final String? subtitle;
  final String? titleSemantics;
  final String? subtitleSemantics;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: titleSemantics ?? title,
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AuthColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.25,
            ),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Semantics(
            label: subtitleSemantics ?? subtitle!,
            child: Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AuthColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
        SizedBox(height: bottomSpacing),
      ],
    );
  }
}

class AuthInlineLink extends StatelessWidget {
  const AuthInlineLink({
    super.key,
    required this.prefix,
    required this.linkText,
    required this.onTap,
  });

  final String prefix;
  final String linkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          const Text(
            '',
            style: TextStyle(height: 0),
          ),
          Text(
            prefix,
            style: const TextStyle(
              color: AuthColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
          ),
          // only the second part is clickable
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10), // ~44px hit-area height
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(6),
              splashFactory: NoSplash.splashFactory, // without the "button" effect
              hoverColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: const Text(
                '', // placeholder for baseline
                style: TextStyle(height: 0),
              ),
            ),
          ),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            splashFactory: NoSplash.splashFactory,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: const Text(
              '',
              style: TextStyle(height: 0),
            ),
          ),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            splashFactory: NoSplash.splashFactory,
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Text(
              linkText,
              style: const TextStyle(
                color: AuthColors.brand,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
                decoration: TextDecoration.none, // without underlining
              ),
            ),
          ),
        ],
      ),
    );
  }
}