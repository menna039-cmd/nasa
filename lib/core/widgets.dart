import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_settings.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'errors.dart';

void showMessage(BuildContext context, String key) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(key))));
}

/// Runs an action and shows a translated message if it throws.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    debugPrint('$e');
    if (context.mounted) showMessage(context, errorKey(e));
    return false;
  }
}

Future<void> openLink(BuildContext context, String url) => guard(context, () async {
      final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!ok) throw Exception('Cannot open $url');
    });

/// Loading, error, empty and offline states for any API screen.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder, this.isEmpty});

  final Future<(T, bool)> Function() load;
  final Widget Function(BuildContext, T) builder;
  final bool Function(T)? isEmpty;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<(T, bool)> _future = widget.load();

  Future<void> _reload() async {
    final next = widget.load();
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {
      // The FutureBuilder shows the error.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(T, bool)>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Skeleton();
        if (snapshot.hasError) {
          return StateMessage(
              icon: Icons.cloud_off, textKey: errorKey(snapshot.error!), onRetry: _reload);
        }
        final (data, fromCache) = snapshot.data as (T, bool);
        if (widget.isEmpty?.call(data) ?? false) {
          return StateMessage(icon: Icons.inbox, textKey: 'empty', onRetry: _reload);
        }
        return Column(children: [
          if (fromCache)
            SafeArea(
              bottom: false,
              child: MaterialBanner(
              content: Text(context.tr('offline')),
              actions: [TextButton(onPressed: _reload, child: Text(context.tr('retry')))],
              ),
            ),
          Expanded(child: RefreshIndicator(onRefresh: _reload, child: widget.builder(context, data))),
        ]);
      },
    );
  }
}

/// Shimmer placeholder shown while data is loading.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHighest,
      highlightColor: colors.outlineVariant,
      child: PageWidth(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final height in [280.0, 32.0, 96.0, 96.0])
              Container(
                height: height,
                margin: const EdgeInsets.only(bottom: 16),
                decoration:
                    BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              ),
          ],
        ),
      ),
    );
  }
}

class StateMessage extends StatelessWidget {
  const StateMessage({super.key, required this.icon, required this.textKey, this.onRetry});

  final IconData icon;
  final String textKey;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Reveal(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 56, color: Theme.of(context).colorScheme.secondary),
              const SizedBox(height: 16),
              Text(context.tr(textKey),
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
              if (onRetry != null) ...[
                const SizedBox(height: 20),
                FilledButton(onPressed: onRetry, child: Text(context.tr('retry'))),
              ],
            ]),
          ),
        ),
      );
}

/// Keeps lists readable on tablets and computers.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, this.max = 760, required this.child});

  final double max;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: max), child: child),
      );
}

/// Page margins, with free space under the floating navigation bar.
EdgeInsets pagePadding(BuildContext context, {double top = 8}) =>
    EdgeInsets.fromLTRB(20, top, 20, MediaQuery.paddingOf(context).bottom + 24);

/// Fades and lifts its child once. [order] makes list items appear in turn.
class Reveal extends StatefulWidget {
  const Reveal({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const _step = 70;
  static const _length = 600;
  late final int _wait = (widget.order % 10) * _step;
  late final _controller = AnimationController(
      vsync: this, duration: Duration(milliseconds: _wait + _length))
    ..forward();
  late final _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(_wait / (_wait + _length), 1, curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _curve,
        child: MatrixTransition(
          animation: _curve,
          onTransform: (v) => Matrix4.translationValues(0, 28 * (1 - v), 0),
          child: widget.child,
        ),
      );
}

/// Rounded see-through surface used for cards and groups.
class Panel extends StatelessWidget {
  const Panel({super.key, this.padding = EdgeInsets.zero, this.onTap, required this.child});

  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface.withValues(alpha: 0.78),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Heart or bookmark that pops when the user saves something.
class SaveButton extends StatefulWidget {
  const SaveButton({
    super.key,
    required this.stream,
    required this.onChanged,
    required this.icon,
    required this.savedIcon,
  });

  final Stream<bool> Function() stream;
  final Future<void> Function(bool save) onChanged;
  final IconData icon;
  final IconData savedIcon;

  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton> {
  late final _stream = widget.stream();

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
        stream: _stream,
        builder: (context, snapshot) {
          final isSaved = snapshot.data ?? false;
          return IconButton.filled(
            tooltip: context.tr(isSaved ? 'unsave' : 'save'),
            style: IconButton.styleFrom(
              fixedSize: const Size(54, 54),
              backgroundColor: isSaved ? AppTheme.gold : AppTheme.space.withValues(alpha: 0.6),
              foregroundColor: isSaved ? AppTheme.space : Colors.white,
            ),
            onPressed: () => guard(context, () => widget.onChanged(!isSaved)),
            icon: TweenAnimationBuilder<double>(
              key: ValueKey(isSaved),
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, value, child) => Transform.scale(scale: value, child: child),
              child: Icon(isSaved ? widget.savedIcon : widget.icon),
            ),
          );
        },
      );
}

/// NASA can resize its own pictures, so ask for a smaller file when possible.
/// Links from other sites are returned unchanged.
String resizedImageUrl(String url, int size) {
  const original = 'https://assets.science.nasa.gov/content/dam/science/';
  const resizer = 'https://assets.science.nasa.gov/dynamicimage/assets/science/';
  if (!url.startsWith(original) || url.contains('?')) return url;
  return '${url.replaceFirst(original, resizer)}?w=$size&h=$size&fit=clip';
}

/// Network image that follows the "image quality" setting.
class NetImage extends StatelessWidget {
  const NetImage(this.url,
      {super.key,
      this.height,
      this.width,
      this.fit = BoxFit.cover,
      this.thumbnail = false,
      this.fullSize = false,
      this.hideOnError = false});

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final bool thumbnail;

  /// Used by the HD viewer: always the original file.
  final bool fullSize;

  /// Some news sites block their pictures, so the card can go without one.
  final bool hideOnError;

  @override
  Widget build(BuildContext context) {
    final high = context.select<AppSettings, bool>((s) => s.highQualityImages);
    final fallback = hideOnError ? const SizedBox.shrink() : _placeholder(context);
    if (url.isEmpty) return fallback;
    // Phones cannot draw textures much larger than 4096 pixels.
    if (fullSize) return _image(url, 4096, fallback);
    final size = thumbnail ? (high ? 400 : 200) : (high ? 1600 : 640);
    final resized = resizedImageUrl(url, size);
    // If the resized copy fails, try the original before showing the icon.
    return _image(resized, size, resized == url ? fallback : _image(url, size, fallback));
  }

  Widget _image(String source, int cacheWidth, Widget onError) => Image.network(
        source,
        height: height,
        width: width,
        fit: fit,
        cacheWidth: cacheWidth,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (_, _, _) => onError,
        loadingBuilder: (context, child, progress) => progress == null
            ? TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 600),
                builder: (_, value, image) => Opacity(opacity: value, child: image),
                child: child)
            : _placeholder(context),
      );

  Widget _placeholder(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.surfaceContainerHighest, colors.surface],
        ),
      ),
      child: Icon(Icons.public, color: colors.outline),
    );
  }
}
