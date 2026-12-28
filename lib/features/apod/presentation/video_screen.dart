import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets.dart';
import '../domain/apod.dart';

/// Screen: plays the video of the day (YouTube or MP4) inside the app.
class VideoScreen extends StatelessWidget {
  const VideoScreen({super.key, required this.apod});

  final Apod apod;

  @override
  Widget build(BuildContext context) {
    final youtubeId = apod.youtubeId;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(apod.title),
        actions: [
          IconButton(
            tooltip: context.tr('openSource'),
            icon: const Icon(Icons.open_in_new),
            onPressed: () => openLink(context, apod.pageUrl),
          ),
        ],
      ),
      body: Center(
        child: youtubeId != null ? _YoutubeVideo(id: youtubeId) : _FileVideo(url: apod.videoUrl),
      ),
    );
  }
}

class _YoutubeVideo extends StatefulWidget {
  const _YoutubeVideo({required this.id});

  final String id;

  @override
  State<_YoutubeVideo> createState() => _YoutubeVideoState();
}

class _YoutubeVideoState extends State<_YoutubeVideo> {
  late final _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.id,
    params: const YoutubePlayerParams(showFullscreenButton: true),
  );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => YoutubePlayer(controller: _controller);
}

class _FileVideo extends StatefulWidget {
  const _FileVideo({required this.url});

  final String url;

  @override
  State<_FileVideo> createState() => _FileVideoState();
}

class _FileVideoState extends State<_FileVideo> {
  late final _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  late final Future<void> _ready = _controller.initialize();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
        future: _ready,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(context.tr('errVideo'), style: const TextStyle(color: Colors.white));
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const CircularProgressIndicator();
          }
          return ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, video, _) => Column(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: AspectRatio(aspectRatio: video.aspectRatio, child: VideoPlayer(_controller)),
              ),
              VideoProgressIndicator(_controller, allowScrubbing: true),
              IconButton(
                iconSize: 56,
                color: Colors.white,
                icon: Icon(video.isPlaying ? Icons.pause_circle : Icons.play_circle),
                onPressed: video.isPlaying ? _controller.pause : _controller.play,
              ),
            ]),
          );
        },
      );
}
