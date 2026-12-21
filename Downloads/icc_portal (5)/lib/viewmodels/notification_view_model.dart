import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/bootcamp.dart';
import '../models/notification_item.dart';

class _ScheduledReminder {
  final String id;
  final String title;
  final String body;
  final DateTime fireAt;
  final String relatedId;

  _ScheduledReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.fireAt,
    required this.relatedId,
  });
}

class NotificationViewModel extends ChangeNotifier {
  final List<NotificationItem> _notifications = [];

  final Set<String> _remindedBootcampIds = {};

  final List<_ScheduledReminder> _scheduledReminders = [];

  Timer? _timer;

  NotificationViewModel() {
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _checkDue());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<NotificationItem> get notifications {
    final sorted = [..._notifications];
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void addNotification({
    required String title,
    required String body,
    required AppNotificationType type,
    String? relatedId,
  }) {
    _notifications.insert(
      0,
      NotificationItem(
        id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        relatedId: relatedId,
      ),
    );
    notifyListeners();
  }

  void markAsRead(String id) {
    final item = _notifications.firstWhere((n) => n.id == id,
        orElse: () => _notifications.first);
    item.isRead = true;
    notifyListeners();
  }

  void markAllAsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void syncBootcampReminders(List<Bootcamp> bootcamps, {int withinDays = 3}) {
    final now = DateTime.now();
    bool didAdd = false;

    for (final bootcamp in bootcamps) {
      final daysUntilStart = bootcamp.startDate.difference(now).inHours / 24;
      final isUpcomingSoon =
          daysUntilStart >= 0 && daysUntilStart <= withinDays;

      if (isUpcomingSoon && !_remindedBootcampIds.contains(bootcamp.id)) {
        _notifications.insert(
          0,
          NotificationItem(
            id: 'reminder_${bootcamp.id}',
            title: 'تذكير: ${bootcamp.title} تبدأ قريبًا',
            body:
                'تبدأ "${bootcamp.title}" (${bootcamp.typeLabel}) في ${bootcamp.location}. لا تفوّت التسجيل!',
            type: AppNotificationType.reminder,
            createdAt: now,
            relatedId: bootcamp.id,
          ),
        );
        _remindedBootcampIds.add(bootcamp.id);
        didAdd = true;
      }
    }

    if (didAdd) notifyListeners();
  }

  void scheduleAssetBookingReminders({
    required String assetId,
    required String assetName,
    required DateTime bookingDateTime,
  }) {
    cancelAssetBookingReminders(assetId);

    final dayBeforeFireAt = bookingDateTime.subtract(const Duration(days: 1));
    final dateLabel = DateFormat('d/M').format(bookingDateTime);
    final timeLabel = DateFormat('h:mm a').format(bookingDateTime);

    _addOrScheduleReminder(
      id: 'asset_dayBefore_$assetId',
      title: 'تذكير: حجزك بعد يوم',
      body: 'لديك حجز لـ "$assetName" غدًا $dateLabel الساعة $timeLabel.',
      fireAt: dayBeforeFireAt,
      relatedId: assetId,
    );

    _addOrScheduleReminder(
      id: 'asset_sameDay_$assetId',
      title: 'اليوم: موعد حجزك',
      body: 'حجزك لـ "$assetName" اليوم الساعة $timeLabel. لا تنسَ الحضور!',
      fireAt: bookingDateTime,
      relatedId: assetId,
    );
  }

  void cancelAssetBookingReminders(String assetId) {
    _scheduledReminders.removeWhere((r) => r.relatedId == assetId);
  }

  void _addOrScheduleReminder({
    required String id,
    required String title,
    required String body,
    required DateTime fireAt,
    required String relatedId,
  }) {
    final now = DateTime.now();
    if (!fireAt.isAfter(now)) {
      _notifications.insert(
        0,
        NotificationItem(
          id: 'notif_$id',
          title: title,
          body: body,
          type: AppNotificationType.reminder,
          createdAt: now,
          relatedId: relatedId,
        ),
      );
      notifyListeners();
    } else {
      _scheduledReminders.add(_ScheduledReminder(
        id: id,
        title: title,
        body: body,
        fireAt: fireAt,
        relatedId: relatedId,
      ));
    }
  }

  void checkDueRemindersNow() => _checkDue();

  void _checkDue() {
    final now = DateTime.now();
    final due =
        _scheduledReminders.where((r) => !r.fireAt.isAfter(now)).toList();
    if (due.isEmpty) return;

    for (final reminder in due) {
      _notifications.insert(
        0,
        NotificationItem(
          id: 'notif_${reminder.id}',
          title: reminder.title,
          body: reminder.body,
          type: AppNotificationType.reminder,
          createdAt: now,
          relatedId: reminder.relatedId,
        ),
      );
      _scheduledReminders.remove(reminder);
    }
    notifyListeners();
  }
}
