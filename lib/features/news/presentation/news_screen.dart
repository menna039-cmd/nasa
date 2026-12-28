import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/widgets.dart';
import '../data/news_repository.dart';
import '../domain/article.dart';
import 'article_screen.dart';

/// Screen: latest space articles, the newest one is the big headline.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  int _limit = 20;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('news'))),
        body: AsyncView<List<Article>>(
          key: ValueKey(_limit),
          load: () => NewsRepository().latest(_limit),
          isEmpty: (list) => list.isEmpty,
          builder: (context, list) => PageWidth(
            child: ListView.builder(
              key: const PageStorageKey('news'),
              padding: pagePadding(context),
              itemCount: list.length + 1,
              itemBuilder: (context, i) {
                if (i == list.length) {
                  return TextButton(
                    onPressed: () => setState(() => _limit += 20),
                    child: Text(context.tr('loadMore')),
                  );
                }
                return Reveal(
                  order: i < 6 ? i : 0,
                  child: i == 0 ? _Headline(article: list[i]) : ArticleTile(article: list[i]),
                );
              },
            ),
          ),
        ),
      );
}

void _openArticle(BuildContext context, Article article) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => ArticleScreen(article: article)));

class _Headline extends StatelessWidget {
  const _Headline({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Panel(
          onTap: () => _openArticle(context, article),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            NetImage(article.imageUrl, height: 210, hideOnError: true),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(article.title,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 10),
                _Source(article: article),
              ]),
            ),
          ]),
        ),
      );
}

class ArticleTile extends StatelessWidget {
  const ArticleTile({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Panel(
          padding: const EdgeInsets.all(12),
          onTap: () => _openArticle(context, article),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: NetImage(article.imageUrl, width: 92, height: 92, thumbnail: true),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(article.title,
                    textDirection: TextDirection.ltr,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15)),
                const SizedBox(height: 6),
                _Source(article: article),
              ]),
            ),
          ]),
        ),
      );
}

/// Site name and date on one line.
class _Source extends StatelessWidget {
  const _Source({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final date = DateTime.tryParse(article.publishedAt)?.toLocal();
    return Row(children: [
      Flexible(
        child: Text(article.source,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.secondary, fontSize: 13, fontWeight: FontWeight.w500)),
      ),
      const SizedBox(width: 10),
      if (date != null)
        Text(MaterialLocalizations.of(context).formatShortMonthDay(date),
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13)),
    ]);
  }
}
