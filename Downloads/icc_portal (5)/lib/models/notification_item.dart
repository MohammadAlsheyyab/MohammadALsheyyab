import 'package:flutter/material.dart';

import '../core/app_colors.dart';

enum AppNotificationType {
  reminder,
  system,
  announcement,
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final AppNotificationType type;
  final DateTime createdAt;
  final String? relatedId;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.relatedId,
    this.isRead = false,
  });

  IconData get icon {
    switch (type) {
      case AppNotificationType.reminder:
        return Icons.alarm_rounded;
      case AppNotificationType.system:
        return Icons.info_rounded;
      case AppNotificationType.announcement:
        return Icons.campaign_rounded;
    }
  }

  Color get color {
    switch (type) {
      case AppNotificationType.reminder:
        return AppColors.warning;
      case AppNotificationType.system:
        return AppColors.primary;
      case AppNotificationType.announcement:
        return AppColors.secondary;
    }
  }
}
