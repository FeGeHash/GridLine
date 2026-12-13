import 'package:flutter/material.dart';
import '../api/news_service.dart';
import '../models/news_article.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _service = NewsService();
  List<NewsArticle> _articles = [];
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'All';

  List<NewsArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;

  List<NewsArticle> get filteredArticles {
    if (_selectedCategory == 'All') return _articles;
    return _articles.where((a) => a.category == _selectedCategory).toList();
  }

  List<String> get categories => [
        'All',
        ...{
          for (final article in _articles) article.category
        }.toList()..sort(),
      ];

  Future<void> loadNews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _articles = await _service.fetchNews();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
