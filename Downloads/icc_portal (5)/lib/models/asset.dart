enum AssetStatus {
  available,
  borrowed,
  reserved,
  maintenance,
}

class Asset {
  final String id;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final AssetStatus status;
  final String? borrowedBy;
  final DateTime? bookingDateTime;
  final DateTime? availableFrom;
  final String location;

  const Asset({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.status,
    required this.location,
    this.borrowedBy,
    this.bookingDateTime,
    this.availableFrom,
  });

  bool get isAvailable => status == AssetStatus.available;

  String get statusLabel {
    switch (status) {
      case AssetStatus.available:
        return 'متاح للحجز';
      case AssetStatus.borrowed:
        return 'مستعار حاليًا';
      case AssetStatus.reserved:
        return 'محجوز';
      case AssetStatus.maintenance:
        return 'تحت الصيانة';
    }
  }

  Asset copyWith({
    AssetStatus? status,
    String? borrowedBy,
    DateTime? bookingDateTime,
    DateTime? availableFrom,
  }) {
    return Asset(
      id: id,
      name: name,
      description: description,
      category: category,
      imageUrl: imageUrl,
      location: location,
      status: status ?? this.status,
      borrowedBy: borrowedBy ?? this.borrowedBy,
      bookingDateTime: bookingDateTime ?? this.bookingDateTime,
      availableFrom: availableFrom ?? this.availableFrom,
    );
  }

  static List<Asset> mockAssets() {
    return [
      const Asset(
        id: 'a1',
        name: 'Arduino Uno R3',
        description: 'لوحة تطوير مثالية لمشاريع الأنظمة المدمجة والاستشعار.',
        category: 'لوحات تطوير',
        imageUrl: 'assets/images/arduino.png',
        status: AssetStatus.available,
        location: 'مختبر الابتكار - الطاولة A',
      ),
      const Asset(
        id: 'a2',
        name: 'Raspberry Pi 5',
        description:
            'حاسب صغير مناسب لمشاريع الذكاء الاصطناعي وإنترنت الأشياء.',
        category: 'أجهزة',
        imageUrl: 'assets/images/raspberry_pi.png',
        status: AssetStatus.borrowed,
        borrowedBy: 'أحمد الزعبي',
        location: 'مختبر الابتكار - الخزانة 2',
      ),
      const Asset(
        id: 'a3',
        name: 'مساحة عمل جماعية - غرفة 1',
        description:
            'غرفة اجتماعات مجهزة بشاشة عرض للعمل الجماعي على المشاريع.',
        category: 'مساحات عمل',
        imageUrl: 'assets/images/workspace.png',
        status: AssetStatus.reserved,
        location: 'الطابق الثاني - جناح النادي',
      ),
      const Asset(
        id: 'a4',
        name: 'VR Headset - Meta Quest',
        description: 'نظارة واقع افتراضي لتجربة مشاريع الواقع الممتد.',
        category: 'أجهزة',
        imageUrl: 'assets/images/vr_headset.png',
        status: AssetStatus.maintenance,
        location: 'مختبر الابتكار - الخزانة 1',
      ),
    ];
  }
}
