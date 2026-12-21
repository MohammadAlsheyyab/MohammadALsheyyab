enum BootcampType {
  bootcamp,
  hackathon,
  workshop,
}

class Bootcamp {
  final String id;
  final String title;
  final String description;
  final BootcampType type;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final int totalSeats;
  final int registeredCount;
  final String imageUrl;
  final List<String> tags;

  const Bootcamp({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.location,
    required this.totalSeats,
    required this.registeredCount,
    required this.imageUrl,
    this.tags = const [],
  });

  int get remainingSeats => totalSeats - registeredCount;

  bool get isFull => remainingSeats <= 0;

  double get occupancyRatio =>
      totalSeats == 0 ? 0 : registeredCount / totalSeats;

  String get typeLabel {
    switch (type) {
      case BootcampType.bootcamp:
        return 'معسكر برمجي';
      case BootcampType.hackathon:
        return 'هاكاثون';
      case BootcampType.workshop:
        return 'ورشة عمل';
    }
  }

  static List<Bootcamp> mockBootcamps() {
    final now = DateTime.now();
    return [
      Bootcamp(
        id: 'b1',
        title: 'Flutter Bootcamp: من الصفر إلى النشر',
        description:
            'معسكر مكثف لتعلم بناء تطبيقات Flutter كاملة ونشرها على المتاجر.',
        type: BootcampType.bootcamp,
        startDate: now.add(const Duration(days: 5)),
        endDate: now.add(const Duration(days: 9)),
        location: 'مقر النادي - القاعة الرئيسية',
        totalSeats: 30,
        registeredCount: 22,
        imageUrl: 'assets/images/flutter_bootcamp.png',
        tags: const ['Flutter', 'Dart', 'مبتدئين'],
      ),
      Bootcamp(
        id: 'b2',
        title: 'ICC Hackathon 2026',
        description:
            'هاكاثون لمدة 24 ساعة لحل مشاكل حقيقية باستخدام التقنية والذكاء الاصطناعي.',
        type: BootcampType.hackathon,
        startDate: now.add(const Duration(days: 14)),
        endDate: now.add(const Duration(days: 15)),
        location: 'الجامعة - المبنى الهندسي',
        totalSeats: 100,
        registeredCount: 100,
        imageUrl: 'assets/images/hackathon.png',
        tags: const ['AI', 'فرق', 'جوائز'],
      ),
      Bootcamp(
        id: 'b3',
        title: 'ورشة أساسيات الذكاء الاصطناعي',
        description: 'ورشة تمهيدية لمفاهيم تعلم الآلة والشبكات العصبية.',
        type: BootcampType.workshop,
        startDate: now.add(const Duration(days: 2)),
        endDate: now.add(const Duration(days: 2, hours: 3)),
        location: 'عن بُعد',
        totalSeats: 50,
        registeredCount: 12,
        imageUrl: 'assets/images/ai_workshop.png',
        tags: const ['AI', 'مبتدئين', 'عن بُعد'],
      ),
    ];
  }
}
