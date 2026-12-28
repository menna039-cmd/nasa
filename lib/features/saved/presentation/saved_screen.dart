import 'package:material_ui/material_ui.dart';

import '../../../core/app_strings.dart';
import '../../../core/errors.dart';
import '../../../core/widgets.dart';
import '../../apod/domain/apod.dart';
import '../../apod/presentation/today_screen.dart';
import '../../news/domain/article.dart';
import '../../news/presentation/news_screen.dart';
import '../data/saved_repository.dart';

/// Two screens in tabs: Favourite pictures and Saved articles.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = SavedRepository();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('saved')),
          bottom: TabBar(tabs: [
            Tab(text: context.tr('favorites')),
            Tab(text: context.tr('savedArticles')),
          ]),
        ),
        body: TabBarView(children: [
          _SavedList<Apod>(
            stream: repository.favorites(),
            itemBuilder: (context, apod) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Panel(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => ApodPage(apod: apod))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(
                    height: 180,
                    child: Hero(tag: 'apod-${apod.date}', child: NetImage(apod.imageUrl)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(apod.title,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(context.niceDate(apod.date),
                          style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
          _SavedList<Article>(
            stream: repository.articles(),
            itemBuilder: (_, article) => ArticleTile(article: article),
          ),
        ]),
      ),
    );
  }
}

class _SavedList<T> extends StatelessWidget {
  const _SavedList({required this.stream, required this.itemBuilder});

  final Stream<List<T>> stream;
  final Widget Function(BuildContext, T) itemBuilder;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<T>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return StateMessage(icon: Icons.error_outline, textKey: errorKey(snapshot.error!));
          }
          final list = snapshot.data;
          if (list == null) return const Skeleton();
          if (list.isEmpty) return const StateMessage(icon: Icons.favorite_border, textKey: 'emptySaved');
          return PageWidth(
            child: ListView.builder(
              padding: pagePadding(context, top: 18),
              itemCount: list.length,
              itemBuilder: (context, i) =>
                  Reveal(order: i < 6 ? i : 0, child: itemBuilder(context, list[i])),
            ),
          );
        },
      );
}
