import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    const loader = SvgAssetLoader('assets/images/bg_waves.svg');
    const loader2 = SvgAssetLoader('assets/images/onboarding_screen_logo.svg');
    svg.cache.putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null));
    svg.cache.putIfAbsent(loader2.cacheKey(null), () => loader2.loadBytes(null));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF18171C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/images/bg_waves.svg',
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
            placeholderBuilder: (_) => const ColoredBox(color: Color(0xFF121216)),
            width: double.infinity,
            height: double.infinity,
          ),

          // Контент
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                children: [
                  const Spacer(),
                  Center(
                    child: Column(
                      children: [
                        SvgPicture.asset(
                          'assets/images/onboarding_screen_logo.svg',
                          width: 270,
                          height: 260,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Интеллектуальные решения',
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                            fontSize: 16
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                  ),
                  // логотип, тексты — подставь свои ассеты/стили
                  // ...
                  const Spacer(),
                  SizedBox(
                    width: 358,
                    height: 48,
                    child: FilledButton(
                      onPressed: () {
                        // пример навигации далее (поменяй на свой маршрут)
                        // context.go('/login');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFB0CB1F),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                          'НАЧАТЬ',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            letterSpacing: 0.25
                          )
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}