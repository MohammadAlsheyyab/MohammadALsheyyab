enum NewsType {
  announcement,
  event,
  achievement,
}

class NewsItem {
  final String id;
  final String title;
  final String content;
  final NewsType type;
  final DateTime publishedAt;
  final String imageUrl;
  final bool isPinned;

  const NewsItem({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.publishedAt,
    required this.imageUrl,
    this.isPinned = false,
  });

  String get typeLabel {
    switch (type) {
      case NewsType.announcement:
        return 'إعلان';
      case NewsType.event:
        return 'فعالية';
      case NewsType.achievement:
        return 'إنجاز';
    }
  }

  static List<NewsItem> mockNews() {
    final now = DateTime.now();
    return [
      NewsItem(
        id: 'n1',
        title: 'فتح باب التسجيل في هاكاثون ICC 2026',
        content:
            'يسر نادي الحوسبة والابتكار الإعلان عن فتح باب التسجيل في هاكاثون هذا العام بجوائز قيمة.',
        type: NewsType.event,
        publishedAt: now.subtract(const Duration(hours: 3)),
        imageUrl: 'assets/images/news_hackathon.png',
        isPinned: true,
      ),
      NewsItem(
        id: 'n2',
        title: 'فريق النادي يفوز بالمركز الأول في مسابقة إقليمية',
        content:
            'حقق فريق من طلاب النادي المركز الأول في مسابقة البرمجة الإقليمية للجامعات.',
        type: NewsType.achievement,
        publishedAt: now.subtract(const Duration(days: 1)),
        imageUrl: 'assets/images/news_achievement.png',
      ),
      NewsItem(
        id: 'n3',
        title: 'تحديث ساعات عمل مختبر الابتكار',
        content:
            'تم تحديث ساعات عمل مختبر الابتكار لتصبح من التاسعة صباحًا حتى الثامنة مساءً.',
        type: NewsType.announcement,
        publishedAt: now.subtract(const Duration(days: 2)),
        imageUrl: 'assets/images/news_announcement.png',
      ),
    ];
  }
}
