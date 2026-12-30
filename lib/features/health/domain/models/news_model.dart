import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'entities/news_model.dart';

class NewsProvider extends ChangeNotifier {
  List<NewsModel> _newsPosts = [];
  List<NewsModel> _favoritePosts = [];
  bool _isLoading = false;

  List<NewsModel> get newsPosts => _newsPosts;
  List<NewsModel> get favoritePosts => _favoritePosts;
  bool get isLoading => _isLoading;

  static const String _feed =
      'https://pharmacysyria.com/wp-json/wp/v2/posts?_embed';

  /// The posts of the shop's own site. Without an answer the list stays as it was: the page says that there is nothing to read.
  Future<void> fetchNews() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response =
          await http.get(Uri.parse(_feed)).timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        _newsPosts = [
          for (final post in jsonDecode(response.body) as List<dynamic>)
            NewsModel.fromJson(post),
        ];
      }
    } catch (trouble) {
      debugPrint('the news could not be read: $trouble');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleFavorite(NewsModel post) {
    final index = _favoritePosts.indexWhere((p) => p.id == post.id);
    if (index >= 0) {
      _favoritePosts.removeAt(index);
    } else {
      _favoritePosts.add(post);
    }
    notifyListeners();
  }

  bool isFavorite(int id) {
    return _favoritePosts.any((p) => p.id == id);
  }
}
