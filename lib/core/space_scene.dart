import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Where the planet is and how big it looks. Values are relative to the
/// screen: x and y from 0 to 1, radius compared to the shorter side.
class PlanetPose {
  const PlanetPose(this.x, this.y, this.radius, [this.roll = 0]);

  final double x;
  final double y;
  final double radius;
  final double roll;

  static const hidden = PlanetPose(1.6, -0.6, 0.2, 0.9);
  static const dawn = PlanetPose(0.5, 1.7, 0.75, -0.9);

  static PlanetPose lerp(PlanetPose a, PlanetPose b, double t) => PlanetPose(
        ui.lerpDouble(a.x, b.x, t)!,
        ui.lerpDouble(a.y, b.y, t)!,
        ui.lerpDouble(a.radius, b.radius, t)!,
        ui.lerpDouble(a.roll, b.roll, t)!,
      );
}

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 860;

/// Tells the background where the planet should fly next.
/// [night] keeps the sky dark even when the app theme is light.
class SpaceScene extends ChangeNotifier {
  PlanetPose pose = PlanetPose.dawn;
  bool night = true;

  void flyTo(PlanetPose next, {bool night = true}) {
    pose = next;
    this.night = night;
    notifyListeners();
  }
}

final spaceScene = SpaceScene();

/// Wrap a screen with this to choose the planet position behind it.
class PlanetSpot extends StatefulWidget {
  const PlanetSpot({super.key, required this.pose, this.widePose, this.night = true, required this.child});

  final PlanetPose pose;

  /// Used on computers, where the text sits beside the planet.
  final PlanetPose? widePose;
  final bool night;
  final Widget child;

  @override
  State<PlanetSpot> createState() => _PlanetSpotState();
}

class _PlanetSpotState extends State<PlanetSpot> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final wide = isWide(context) ? widget.widePose : null;
      spaceScene.flyTo(wide ?? widget.pose, night: widget.night);
    });
  }

  @override
  Widget build(BuildContext context) => widget.night
      // Intro screens are always dark, whatever the user theme is.
      ? Theme(data: AppTheme.dark, child: widget.child)
      : widget.child;
}

/// The living sky behind every screen: stars, meteors and the planet.
class SpaceBackground extends StatefulWidget {
  const SpaceBackground({super.key, required this.child});

  final Widget child;

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground> with TickerProviderStateMixin {
  final _seconds = ValueNotifier<double>(0);
  late final Ticker _clock = createTicker((t) => _seconds.value = t.inMicroseconds / 1e6);
  late final _flight =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  PlanetPose _from = PlanetPose.dawn;
  PlanetPose _to = PlanetPose.dawn;
  bool _night = true;
  ui.FragmentShader? _planet;

  PlanetPose get _pose =>
      PlanetPose.lerp(_from, _to, Curves.easeInOutCubic.transform(_flight.value));

  @override
  void initState() {
    super.initState();
    spaceScene.addListener(_fly);
    _loadPlanet();
  }

  Future<void> _loadPlanet() async {
    try {
      final program = await ui.FragmentProgram.fromAsset('shaders/planet.frag');
      if (mounted) setState(() => _planet = program.fragmentShader());
    } catch (e) {
      debugPrint('Planet shader is not supported here: $e');
    }
  }

  void _fly() {
    _from = _pose;
    _to = spaceScene.pose;
    _flight.forward(from: 0);
    if (_night != spaceScene.night) setState(() => _night = spaceScene.night);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the "remove animations" setting of the phone.
    final still = MediaQuery.disableAnimationsOf(context);
    _flight.duration = Duration(milliseconds: still ? 1 : 1600);
    if (still) {
      _clock.stop();
    } else if (!_clock.isActive) {
      _clock.start();
    }
  }

  @override
  void dispose() {
    spaceScene.removeListener(_fly);
    _clock.dispose();
    _flight.dispose();
    _seconds.dispose();
    _planet?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = _night || Theme.of(context).brightness == Brightness.dark;
    return Stack(fit: StackFit.expand, children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [Color(0xFF03141A), Color(0xFF062029), Color(0xFF0A2B31)]
                : const [Color(0xFFDDEDEA), Color(0xFFEEF4F1), Color(0xFFF6F5EE)],
          ),
        ),
      ),
      RepaintBoundary(
        child: AnimatedOpacity(
          // Stars are softer behind the pages that have a lot of text.
          opacity: !dark ? 0 : (_night ? 1 : 0.5),
          duration: const Duration(milliseconds: 700),
          child: CustomPaint(painter: _SkyPainter(_seconds)),
        ),
      ),
      if (_planet != null)
        RepaintBoundary(
          child: CustomPaint(
              painter: _PlanetPainter(_planet!, _seconds, () => _pose,
                  Listenable.merge([_seconds, _flight]))),
        ),
      widget.child,
    ]);
  }
}

class _Star {
  _Star(Random random)
      : x = random.nextDouble(),
        y = random.nextDouble(),
        size = 0.4 + pow(random.nextDouble(), 4) * 1.7,
        phase = random.nextDouble() * 2 * pi,
        speed = 0.5 + random.nextDouble() * 1.6,
        color = [
          const Color(0xFFFFFFFF),
          const Color(0xFFBFEDE4),
          const Color(0xFFFFE1A8),
        ][random.nextInt(3)];

  final double x, y, size, phase, speed;
  final Color color;
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.seconds) : super(repaint: seconds);

  final ValueNotifier<double> seconds;
  static final _stars = List.generate(170, (_) => _Star(_random));
  static final _random = Random(27);

  @override
  void paint(Canvas canvas, Size size) {
    final t = seconds.value;
    final paint = Paint();
    _cloud(canvas, size, const Offset(0.12, 0.22), 0.75, const Color(0x3329A396));
    _cloud(canvas, size, const Offset(0.95, 0.62), 0.7, const Color(0x24C8612F));
    for (final star in _stars) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * star.speed + star.phase));
      // Dimmer near the bottom, where the text is.
      final light = twinkle * (1 - 0.7 * star.y);
      // The whole sky drifts slowly, bigger stars move a little faster.
      final x = (star.x + t * 0.0006 * star.size) % 1.0;
      paint.color = star.color.withValues(alpha: light);
      canvas.drawCircle(Offset(x * size.width, star.y * size.height), star.size, paint);
    }
    _meteor(canvas, size, t);
  }

  void _cloud(Canvas canvas, Size size, Offset at, double scale, Color color) {
    final center = Offset(at.dx * size.width, at.dy * size.height);
    final radius = size.longestSide * scale;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(center, radius, [color, color.withValues(alpha: 0)]),
    );
  }

  /// One shooting star every five seconds, each time from another place.
  void _meteor(Canvas canvas, Size size, double t) {
    const every = 5.0;
    final p = (t % every) / 0.9;
    if (p >= 1) return;
    final random = Random(t ~/ every);
    final start = Offset(size.width * (0.35 + random.nextDouble() * 0.7),
        size.height * random.nextDouble() * 0.4);
    final way = Offset(-0.82, 0.57) * (size.shortestSide * 0.75);
    final head = start + way * p;
    final tail = start + way * max(0, p - 0.3);
    final fade = sin(p * pi);
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
            tail, head, [const Color(0x00FFFFFF), Color.fromRGBO(255, 240, 210, fade)]),
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) => false;
}

class _PlanetPainter extends CustomPainter {
  _PlanetPainter(this.shader, this.seconds, this.pose, Listenable repaint)
      : super(repaint: repaint);

  final ui.FragmentShader shader;
  final ValueNotifier<double> seconds;
  final PlanetPose Function() pose;

  @override
  void paint(Canvas canvas, Size size) {
    final now = pose();
    final radius = now.radius * size.shortestSide;
    final center = Offset(now.x * size.width, now.y * size.height);
    // Only the planet area is painted, and nothing when it is off screen.
    final area = Rect.fromCircle(center: center, radius: radius * 2.35)
        .intersect(Offset.zero & size);
    if (area.width <= 0 || area.height <= 0) return;
    shader
      ..setFloat(0, center.dx)
      ..setFloat(1, center.dy)
      ..setFloat(2, radius)
      ..setFloat(3, now.roll + sin(seconds.value * 0.25) * 0.03)
      ..setFloat(4, seconds.value);
    canvas.drawRect(area, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_PlanetPainter old) => old.shader != shader;
}
