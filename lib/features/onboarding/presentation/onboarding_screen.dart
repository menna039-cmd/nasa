import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../core/app_settings.dart';
import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/space_scene.dart';
import '../../../core/widgets.dart';
import '../../auth/presentation/auth_gate.dart';

/// Screen: 3 slides, shown only on first launch.
/// The planet flies to a new place on every slide.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _poses = [
    PlanetPose(0.5, 0.32, 0.31, -0.38),
    PlanetPose(0.98, 0.26, 0.6, 0.55),
    PlanetPose(0.42, -0.02, 0.72, -0.16),
  ];
  static const _widePoses = [
    PlanetPose(0.74, 0.44, 0.27, -0.38),
    PlanetPose(0.86, 0.4, 0.6, 0.55),
    PlanetPose(0.78, 0.08, 0.72, -0.16),
  ];
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPage(int page) {
    setState(() => _page = page);
    spaceScene.flyTo((isWide(context) ? _widePoses : _poses)[page]);
  }

  Future<void> _finish() async {
    await context.read<AppSettings>().finishOnboarding();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthGate()));
  }

  @override
  Widget build(BuildContext context) => PlanetSpot(
    pose: _poses.first,
    widePose: _widePoses.first,
    child: Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final isLast = _page == _poses.length - 1;
        return Scaffold(
          body: SafeArea(
            child: Container(
              alignment: isWide(context) ? Alignment.topLeft : Alignment.topCenter,
              padding: EdgeInsets.only(left: isWide(context) ? 48 : 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: AppTheme.space.withValues(alpha: 0.55),
                          ),
                          onPressed: _finish,
                          child: Text(context.tr('skip')),
                        ),
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: _poses.length,
                        onPageChanged: _onPage,
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Reveal(
                                order: 2,
                                child: Text(
                                  context.tr('on${i + 1}t'),
                                  style: theme.textTheme.displayMedium,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Reveal(
                                order: 4,
                                child: Text(
                                  context.tr('on${i + 1}b'),
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
                      child: Row(
                        children: [
                          SmoothPageIndicator(
                            controller: _controller,
                            count: _poses.length,
                            effect: ExpandingDotsEffect(
                              dotHeight: 8,
                              dotWidth: 8,
                              expansionFactor: 4,
                              activeDotColor: theme.colorScheme.primary,
                              dotColor: theme.colorScheme.outline,
                            ),
                          ),
                          const Spacer(),
                          FilledButton(
                            onPressed: isLast
                                ? _finish
                                : () => _controller.nextPage(
                                    duration: const Duration(milliseconds: 700),
                                    curve: Curves.easeInOutCubic,
                                  ),
                            child: AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              child: Text(context.tr(isLast ? 'start' : 'next')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
