import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/space_scene.dart';
import '../../apod/presentation/archive_screen.dart';
import '../../apod/presentation/today_screen.dart';
import '../../news/presentation/news_screen.dart';
import '../../saved/presentation/saved_screen.dart';
import '../../settings/presentation/settings_screen.dart';

/// Floating navigation between the five main sections.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _tabs = [
    ('today', Icons.auto_awesome, TodayScreen()),
    ('archive', Icons.calendar_month, ArchiveScreen()),
    ('news', Icons.rocket_launch, NewsScreen()),
    ('saved', Icons.favorite, SavedScreen()),
    ('settings', Icons.tune, SettingsScreen()),
  ];
  int _index = 0;

  @override
  Widget build(BuildContext context) => PlanetSpot(
        pose: PlanetPose.hidden,
        night: false,
        child: Scaffold(
          extendBody: true,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            // The old tab leaves first, then the new one appears.
            switchInCurve: const Interval(0.35, 1, curve: Curves.easeOut),
            switchOutCurve: const Interval(0.65, 1, curve: Curves.easeIn),
            child: KeyedSubtree(key: ValueKey(_index), child: _tabs[_index].$3),
          ),
          bottomNavigationBar: _FloatingBar(
            index: _index,
            items: [for (final (key, icon, _) in _tabs) (context.tr(key), icon)],
            onTap: (i) => setState(() => _index = i),
          ),
        ),
      );
}

class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.index, required this.items, required this.onTap});

  final int index;
  final List<(String, IconData)> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const moving = Duration(milliseconds: 420);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 70,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Stack(children: [
                  AnimatedAlign(
                    duration: moving,
                    curve: Curves.easeOutBack,
                    alignment: AlignmentDirectional(-1 + 2 * index / (items.length - 1), 0),
                    child: FractionallySizedBox(
                      widthFactor: 1 / items.length,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                            color: colors.primary, borderRadius: BorderRadius.circular(22)),
                      ),
                    ),
                  ),
                  Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final (i, (label, icon)) in items.indexed)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == index,
                          label: label,
                          excludeSemantics: true,
                          onTap: () => onTap(i),
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22),
                              onTap: () => onTap(i),
                              child: _item(context, label, icon, i == index, moving),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
      BuildContext context, String label, IconData icon, bool selected, Duration moving) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.onPrimary : colors.onSurfaceVariant;
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      AnimatedScale(
        scale: selected ? 1.12 : 1,
        duration: moving,
        curve: Curves.easeOutBack,
        child: Icon(icon, size: 22, color: color),
      ),
      const SizedBox(height: 3),
      Text(label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 11.5,
              height: 1.3,
              color: color,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
    ]);
  }
}
