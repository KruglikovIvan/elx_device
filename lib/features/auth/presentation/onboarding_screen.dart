import 'package:elx_device/features/auth/presentation/providers/auth_bootstrap.dart';
import 'package:elx_device/features/auth/presentation/providers/onboarding_prefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'ui/auth_theme.dart';
import 'widgets/auth_widgets.dart';
import 'package:elx_device/app/router.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenW = MediaQuery.sizeOf(context).width;

    return AuthScaffold(
      background: SvgPicture.asset(
        'assets/images/bg_waves.svg',
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        placeholderBuilder: (_) => const ColoredBox(color: AuthColors.bg),
      ),
      children: [
        const Spacer(),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/images/onboarding_screen_logo.svg',
                width: screenW * 0.69,
                fit: BoxFit.contain,
                semanticsLabel: 'ELX-DEVICE',
              ),
              const SizedBox(height: 14),
              const Text(
                'Интеллектуальные решения',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AuthColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        FilledButton(
          onPressed: () async {
            await ref.read(markOnboardingSeenProvider)();

            ref.invalidate(onboardingSeenProvider);
            ref.invalidate(authBootstrapProvider);

            if (!context.mounted) return;
            context.goNamed(AppRoute.login.name);
          },
          style: authPrimaryButtonStyle(),
          child: const Text('НАЧАТЬ'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}