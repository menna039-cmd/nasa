import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/widgets.dart';
import '../../saved/data/saved_repository.dart';
import '../data/apod_repository.dart';
import '../domain/apod.dart';
import 'explanation_screen.dart';
import 'hd_viewer_screen.dart';
import 'video_screen.dart';

/// Screen: Picture of the Day.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AsyncView<List<Apod>>(
      load: ApodRepository().latest,
      isEmpty: (list) => list.isEmpty,
      builder: (_, list) => ApodView(apod: list.first),
    ),
  );
}

/// The picture with its story and actions, shared by Today, Archive and Saved.
/// Phones show the text under the picture, wide screens show it beside.
class ApodView extends StatelessWidget {
  const ApodView({super.key, required this.apod});

  final Apod apod;

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  /// Plays the video in the app, or opens the NASA page if it has no link.
  void _openMedia(BuildContext context) {
    if (!apod.isVideo) {
      _open(context, HdViewerScreen(url: apod.imageUrl, title: apod.title));
    } else if (apod.videoUrl.isEmpty) {
      openLink(context, apod.pageUrl);
    } else {
      _open(context, VideoScreen(apod: apod));
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: LayoutBuilder(
      builder: (context, box) {
        final photo = _Photo(apod: apod, onTap: () => _openMedia(context));
        if (box.maxWidth < 860) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
            children: [
              SizedBox(
                height: box.maxHeight * 0.5,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
                  child: photo,
                ),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(24, 24, 24, 0), child: _story(context)),
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              flex: 6,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.paddingOf(context).bottom + 20),
                child: ClipRRect(borderRadius: BorderRadius.circular(36), child: photo),
              ),
            ),
            Expanded(
              flex: 5,
              child: Center(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    36,
                    32,
                    48,
                    MediaQuery.paddingOf(context).bottom + 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: _story(context, wide: true),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _story(BuildContext context, {bool wide = false}) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // NASA texts are always English, so keep them left to right.
        Reveal(
          order: 2,
          child: Text(
            apod.title,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.headlineLarge,
          ),
        ),
        if (apod.credit.isNotEmpty)
          Reveal(
            order: 3,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                apod.credit,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            ),
          ),
        const SizedBox(height: 18),
        Reveal(
          order: 4,
          child: Text(
            apod.explanation,
            textDirection: TextDirection.ltr,
            maxLines: wide ? 6 : 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 22),
        Reveal(
          order: 5,
          child: FilledButton.icon(
            onPressed: () => _open(context, ExplanationScreen(apod: apod)),
            icon: const Icon(Icons.auto_stories),
            label: Text(context.tr('readMore')),
          ),
        ),
        const SizedBox(height: 14),
        Reveal(
          order: 6,
          child: OutlinedButton.icon(
            onPressed: () => _openMedia(context),
            icon: Icon(apod.isVideo ? Icons.play_circle : Icons.zoom_out_map),
            label: Text(context.tr(apod.isVideo ? 'video' : 'hd')),
          ),
        ),
      ],
    );
  }
}

/// The picture breathes slowly, with a big day number and the save button.
class _Photo extends StatefulWidget {
  const _Photo({required this.apod, required this.onTap});

  final Apod apod;
  final VoidCallback onTap;

  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> with SingleTickerProviderStateMixin {
  late final _zoom = AnimationController(vsync: this, duration: const Duration(seconds: 18));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _zoom.stop();
    } else if (!_zoom.isAnimating) {
      _zoom.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apod = widget.apod;
    final saved = SavedRepository();
    final date = DateTime.tryParse(apod.date);
    final text = Theme.of(context).textTheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        ScaleTransition(
          scale: Tween(
            begin: 1.0,
            end: 1.14,
          ).animate(CurvedAnimation(parent: _zoom, curve: Curves.easeInOut)),
          child: Hero(tag: 'apod-${apod.date}', child: NetImage(apod.imageUrl)),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.28, 0.5, 1],
              colors: [Color(0x9903141A), Color(0x0003141A), Color(0x0003141A), Color(0xE603141A)],
            ),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: widget.onTap, child: const SizedBox.expand()),
        ),
        if (apod.isVideo)
          const IgnorePointer(
            child: Center(child: Icon(Icons.play_circle, size: 84, color: Colors.white)),
          ),
        PositionedDirectional(
          start: 24,
          end: 20,
          bottom: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: IgnorePointer(
                  child: date == null
                      ? const SizedBox()
                      : Reveal(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.dayNumber(date.day),
                                style: text.displayMedium?.copyWith(
                                  fontSize: 84,
                                  height: 1,
                                  color: AppTheme.gold,
                                ),
                              ),
                              Text(
                                MaterialLocalizations.of(context).formatMonthYear(date),
                                style: text.titleMedium?.copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              SaveButton(
                stream: () => saved.isFavorite(apod.date),
                onChanged: (save) => saved.setFavorite(apod, save),
                icon: Icons.favorite_border,
                savedIcon: Icons.favorite,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Full page for one entry opened from a list.
class ApodPage extends StatelessWidget {
  const ApodPage({super.key, required this.apod});

  final Apod apod;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: BackButton(
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.space.withValues(alpha: 0.6),
            foregroundColor: Colors.white,
          ),
        ),
      ),
    ),
    body: ApodView(apod: apod),
  );
}
