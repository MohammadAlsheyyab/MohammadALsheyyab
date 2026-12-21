import 'package:flutter/material.dart';

import '../models/news.dart';

class NewsViewModel extends ChangeNotifier {
  List<NewsItem> _allNews = [];
  bool _isLoading = false;

  NewsViewModel() {
    _loadNews();
  }

  bool get isLoading => _isLoading;

  List<NewsItem> get allNews => _allNews;

  List<NewsItem> get newsFeed {
    final sorted = [..._allNews];
    sorted.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.publishedAt.compareTo(a.publishedAt);
    });
    return sorted;
  }

  Future<void> _loadNews() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));
    _allNews = NewsItem.mockNews();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() => _loadNews();

  void addNews({
    required String title,
    required String content,
    required NewsType type,
    bool isPinned = false,
  }) {
    final newItem = NewsItem(
      id: 'n${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      content: content,
      type: type,
      publishedAt: DateTime.now(),
      imageUrl: 'assets/images/placeholder_news.png',
      isPinned: isPinned,
    );
    _allNews.insert(0, newItem);
    notifyListeners();
  }

  void deleteNews(String newsId) {
    _allNews.removeWhere((n) => n.id == newsId);
    notifyListeners();
  }
}
