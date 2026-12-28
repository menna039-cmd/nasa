import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/widgets.dart';
import '../data/apod_repository.dart';
import '../domain/apod.dart';
import 'today_screen.dart';

/// Screen: month grid + date picker.
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final _repository = ApodRepository();
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _changeMonth(int step) =>
      setState(() => _month = DateTime(_month.year, _month.month + step));

  Future<void> _pickDate() => guard(context, () async {
        final date = await showDatePicker(
          context: context,
          firstDate: DateTime(1995, 6, 20),
          lastDate: DateTime.now(),
        );
        if (date == null) return;
        final (list, _) = await _repository.byDate(date);
        if (!mounted) return;
        if (list.isEmpty) return showMessage(context, 'empty');
        await Navigator.push(
            context, MaterialPageRoute(builder: (_) => ApodPage(apod: list.first)));
      });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrent = _month.year == now.year && _month.month == now.month;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('archive')), actions: [
        IconButton(
          tooltip: context.tr('pickDate'),
          icon: const Icon(Icons.calendar_month),
          onPressed: _pickDate,
        ),
        const SizedBox(width: 12),
      ]),
      body: Column(children: [
        PageWidth(
          max: 1100,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  layoutBuilder: (current, _) => current!,
                  child: SizedBox(
                    key: ValueKey(_month),
                    width: double.infinity,
                    child: Text(MaterialLocalizations.of(context).formatMonthYear(_month),
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                ),
              ),
              IconButton(
                  tooltip: context.tr('previousMonth'),
                  onPressed: () => _changeMonth(-1),
                  icon: const Icon(Icons.arrow_back)),
              IconButton(
                  tooltip: context.tr('nextMonth'),
                  onPressed: isCurrent ? null : () => _changeMonth(1),
                  icon: const Icon(Icons.arrow_forward)),
            ]),
          ),
        ),
        Expanded(
          child: AsyncView<List<Apod>>(
            key: ValueKey(_month),
            load: () => _repository.month(_month),
            isEmpty: (list) => list.isEmpty,
            builder: (context, list) => PageWidth(
              max: 1100,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // The newest picture is a wide banner over the grid.
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: SizedBox(
                          height: 230, child: Reveal(child: _DayTile(apod: list.first, big: true))),
                    ),
                  ),
                  SliverPadding(
                    padding: pagePadding(context, top: 0),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 210,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.86),
                      itemCount: list.length - 1,
                      itemBuilder: (_, i) => Reveal(
                          order: i < 8 ? i + 1 : i % 2, child: _DayTile(apod: list[i + 1])),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// One day of the month: the picture with its day number.
class _DayTile extends StatelessWidget {
  const _DayTile({required this.apod, this.big = false});

  final Apod apod;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final day = DateTime.tryParse(apod.date)?.day ?? 0;
    return Semantics(
      button: true,
      label: '${context.niceDate(apod.date)}, ${apod.title}',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(fit: StackFit.expand, children: [
          Hero(tag: 'apod-${apod.date}', child: NetImage(apod.imageUrl, thumbnail: !big)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Color(0x0003141A), Color(0xE603141A)],
              ),
            ),
          ),
          PositionedDirectional(
            start: 14,
            end: 14,
            bottom: 12,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(context.dayNumber(day),
                  style: text.displayMedium
                      ?.copyWith(fontSize: big ? 52 : 32, height: 1.1, color: AppTheme.gold)),
              Text(apod.title,
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white, fontSize: big ? 16 : 12.5)),
            ]),
          ),
          if (apod.isVideo)
            const PositionedDirectional(
                top: 12, end: 12, child: Icon(Icons.play_circle, color: Colors.white)),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => ApodPage(apod: apod))),
            ),
          ),
        ]),
      ),
    );
  }
}
