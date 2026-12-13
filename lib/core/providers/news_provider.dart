import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/news_service.dart';
import '../models/news_article.dart';

class NewsProvider extends ChangeNotifier {
  NewsProvider({NewsService? service}) : _service = service ?? NewsService();
  final NewsService _service;
  List<NewsArticle> _articles = [];
  Set<String> _bookmarks = {};
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'All news';
  bool _showBookmarksOnly = false;

  List<NewsArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  bool get showBookmarksOnly => _showBookmarksOnly;
  int get bookmarkCount => _bookmarks.length;

  List<NewsArticle> get filteredArticles {
    var filtered = _articles;
    if (_selectedCategory != 'All news') {
      filtered =
          filtered.where((a) => a.topics.contains(_selectedCategory)).toList();
    }
    if (_showBookmarksOnly) {
      filtered = filtered.where((a) => _bookmarks.contains(a.url)).toList();
    }
    return filtered;
  }

  List<String> get categories => ['All news', ...NewsArticle.categories];
  bool _canFilter = false;
  bool get canFilter => _canFilter;

  void updateFilterAccess(bool enabled) {
    if (_canFilter == enabled) return;
    _canFilter = enabled;
    if (!enabled) _selectedCategory = 'All news';
    notifyListeners();
  }

  bool isBookmarked(String url) => _bookmarks.contains(url);

  DateTime? _lastUpdated;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Duration get untilRefresh {
    final updated = _lastUpdated;
    if (updated == null) return Duration.zero;
    final remaining =
        updated.add(const Duration(minutes: 15)).difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  Future<void> refreshIfDue() async {
    if (untilRefresh == Duration.zero) {
      await loadNews();
    }
  }

  Future<void> loadNews() async {
    if (_isLoading || _disposed) return;
    _isLoading = true;
    _error = null;
    if (!_disposed) notifyListeners();

    try {
      final fresh = await _service.fetchNews();
      if (fresh.isEmpty) {
        _error = 'Unable to refresh news. Check your connection.';
      } else {
        _articles = fresh;
        _lastUpdated = DateTime.now();
        if (!categories.contains(_selectedCategory))
          _selectedCategory = 'All news';
      }
    } catch (e) {
      _error = 'Unable to refresh news. Try again.';
    }

    _isLoading = false;
    if (!_disposed) notifyListeners();
  }

  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('bookmarks') ?? [];
    _bookmarks = data.toSet();
    if (!_disposed) notifyListeners();
  }

  Future<void> toggleBookmark(String url) async {
    if (_bookmarks.contains(url)) {
      _bookmarks.remove(url);
    } else {
      _bookmarks.add(url);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('bookmarks', _bookmarks.toList());
    if (!_disposed) notifyListeners();
  }

  void selectCategory(String category) {
    if ((!_canFilter && category != 'All news') ||
        !categories.contains(category)) return;
    _selectedCategory = category;
    _showBookmarksOnly = false;
    if (!_disposed) notifyListeners();
  }

  void toggleBookmarksView() {
    _showBookmarksOnly = !_showBookmarksOnly;
    if (_showBookmarksOnly) {
      _selectedCategory = 'All news';
    }
    if (!_disposed) notifyListeners();
  }
}
