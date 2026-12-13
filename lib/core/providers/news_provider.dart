import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../api/news_service.dart';
import '../models/news_article.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _service = NewsService();
  List<NewsArticle> _articles = [];
  Set<String> _bookmarks = {};
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'All';
  bool _showBookmarksOnly = false;

  List<NewsArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  bool get showBookmarksOnly => _showBookmarksOnly;
  int get bookmarkCount => _bookmarks.length;

  List<NewsArticle> get filteredArticles {
    var filtered = _articles;
    if (_selectedCategory != 'All') {
      filtered = filtered.where((a) => a.category == _selectedCategory).toList();
    }
    if (_showBookmarksOnly) {
      filtered = filtered.where((a) => _bookmarks.contains(a.url)).toList();
    }
    return filtered;
  }

  List<String> get categories => [
        'All',
        ...{
          for (final article in _articles) article.category
        }.toList()..sort(),
      ];

  bool isBookmarked(String url) => _bookmarks.contains(url);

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

  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('bookmarks') ?? [];
    _bookmarks = data.toSet();
    notifyListeners();
  }

  Future<void> toggleBookmark(String url) async {
    if (_bookmarks.contains(url)) {
      _bookmarks.remove(url);
    } else {
      _bookmarks.add(url);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('bookmarks', _bookmarks.toList());
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    _showBookmarksOnly = false;
    notifyListeners();
  }

  void toggleBookmarksView() {
    _showBookmarksOnly = !_showBookmarksOnly;
    if (_showBookmarksOnly) {
      _selectedCategory = 'All';
    }
    notifyListeners();
  }
}
