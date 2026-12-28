import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets.dart';
import '../../saved/data/saved_repository.dart';
import '../domain/article.dart';

/// Screen: article summary and source link.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final saved = SavedRepository();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('articleDetails')), actions: [
        SaveButton(
          stream: () => saved.isArticleSaved(article.id),
          onChanged: (save) => saved.setArticle(article, save),
          icon: Icons.bookmark_border,
          savedIcon: Icons.bookmark,
        ),
        const SizedBox(width: 16),
      ]),
      body: PageWidth(
        max: 680,
        child: ListView(padding: pagePadding(context), children: [
          Reveal(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: NetImage(article.imageUrl, height: 240),
            ),
          ),
          const SizedBox(height: 24),
          Reveal(
            order: 1,
            child: Text(article.title,
                textDirection: TextDirection.ltr, style: theme.textTheme.headlineMedium),
          ),
          const SizedBox(height: 12),
          Reveal(
            order: 2,
            child: Text(article.source,
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: theme.colorScheme.secondary)),
          ),
          Text(context.niceDate(article.publishedAt.split('T').first),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          Reveal(
            order: 3,
            child: Text(article.summary,
                textDirection: TextDirection.ltr, style: theme.textTheme.bodyLarge),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => openLink(context, article.url),
            icon: const Icon(Icons.open_in_new),
            label: Text(context.tr('openSource')),
          ),
        ]),
      ),
    );
  }
}
