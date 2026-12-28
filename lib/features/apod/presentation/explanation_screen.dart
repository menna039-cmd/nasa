import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets.dart';
import '../domain/apod.dart';

/// Screen: full NASA explanation (English, as published).
class ExplanationScreen extends StatelessWidget {
  const ExplanationScreen({super.key, required this.apod});

  final Apod apod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('explanation'))),
      body: PageWidth(
        max: 680,
        child: ListView(padding: pagePadding(context), children: [
          Reveal(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: NetImage(apod.imageUrl, height: 200),
            ),
          ),
          const SizedBox(height: 28),
          Reveal(
            order: 1,
            child: Text(apod.title,
                textDirection: TextDirection.ltr, style: theme.textTheme.headlineLarge),
          ),
          const SizedBox(height: 10),
          Reveal(
            order: 2,
            child: Text(context.niceDate(apod.date),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary)),
          ),
          const SizedBox(height: 24),
          Reveal(
            order: 3,
            child: SelectableText(apod.explanation,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.85)),
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: () => openLink(context, apod.pageUrl),
            icon: const Icon(Icons.open_in_new),
            label: Text(context.tr('openSource')),
          ),
        ]),
      ),
    );
  }
}
