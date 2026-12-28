import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../apod/domain/apod.dart';
import '../../news/domain/article.dart';

/// Favourites and saved articles under users/{uid}.
class SavedRepository {
  DocumentReference<Map<String, dynamic>> get _user => FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid);

  CollectionReference<Map<String, dynamic>> get _favorites => _user.collection('favorites');
  CollectionReference<Map<String, dynamic>> get _articles => _user.collection('articles');

  Stream<bool> isFavorite(String date) => _favorites.doc(date).snapshots().map((d) => d.exists);

  Stream<bool> isArticleSaved(int id) => _articles.doc('$id').snapshots().map((d) => d.exists);

  Stream<List<Apod>> favorites() => _favorites
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Apod.fromJson(d.data())).toList());

  Stream<List<Article>> articles() => _articles
      .orderBy('published_at', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Article.fromJson(d.data())).toList());

  Future<void> setFavorite(Apod apod, bool save) => save
      ? _favorites.doc(apod.date).set(apod.toJson())
      : _favorites.doc(apod.date).delete();

  Future<void> setArticle(Article article, bool save) => save
      ? _articles.doc('${article.id}').set(article.toJson())
      : _articles.doc('${article.id}').delete();
}
