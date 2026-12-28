import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_strings.dart';
import '../../../core/space_scene.dart';
import '../../auth/presentation/auth_gate.dart';
import 'onboarding_screen.dart';

/// Screen: the planet rises with the app name, then Onboarding or AuthGate.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 3200), () {
      final seen = context.read<AppSettings>().seenOnboarding;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => seen ? const AuthGate() : const OnboardingScreen()),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PlanetSpot(
        pose: const PlanetPose(0.5, 0.4, 0.25, -0.38),
        child: Scaffold(
          body: Align(
            alignment: const Alignment(0, 0.56),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 2400),
              curve: const Interval(0.4, 1, curve: Curves.easeOutCubic),
              builder: (context, value, _) {
                final text = Theme.of(context).textTheme;
                final isArabic = Localizations.localeOf(context).languageCode == 'ar';
                return Opacity(
                  opacity: value,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    // Arabic letters are joined, so only Latin letters slide.
                    Text(context.tr('appName'),
                        style: text.displayMedium
                            ?.copyWith(letterSpacing: isArabic ? 0 : 18 * (1 - value))),
                    const SizedBox(height: 10),
                    Text(context.tr('tagline'), style: text.bodyLarge),
                  ]),
                );
              },
            ),
          ),
        ),
      );
}
