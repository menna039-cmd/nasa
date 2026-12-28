import 'package:material_ui/material_ui.dart';

import '../../../core/widgets.dart';

/// Screen: zoomable full-screen image in its original quality.
class HdViewerScreen extends StatelessWidget {
  const HdViewerScreen({super.key, required this.url, required this.title});

  final String url;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(title),
        ),
        body: InteractiveViewer(
          maxScale: 6,
          child: Center(child: NetImage(url, fit: BoxFit.contain, fullSize: true)),
        ),
      );
}
