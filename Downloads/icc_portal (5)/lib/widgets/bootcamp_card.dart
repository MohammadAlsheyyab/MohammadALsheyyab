import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/bootcamp.dart';

class BootcampCard extends StatelessWidget {
  final Bootcamp bootcamp;
  final bool isRegistered;
  final VoidCallback? onRegister;

  const BootcampCard({
    super.key,
    required this.bootcamp,
    required this.isRegistered,
    this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d/M');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(bootcamp.typeLabel,
                      style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                Text(
                  '${dateFormat.format(bootcamp.startDate)} - ${dateFormat.format(bootcamp.endDate)}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11.5),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(bootcamp.title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15.5)),
            const SizedBox(height: 4),
            Text(bootcamp.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12.5)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: bootcamp.occupancyRatio.clamp(0, 1),
                minHeight: 6,
                backgroundColor: AppColors.background,
                color: bootcamp.isFull ? AppColors.danger : AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    bootcamp.isFull
                        ? 'اكتمل عدد المقاعد'
                        : '${bootcamp.remainingSeats} مقعد متبقٍّ من ${bootcamp.totalSeats}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11.5),
                  ),
                ),
                SizedBox(
                  height: 32,
                  child: FilledButton(
                    onPressed:
                        (bootcamp.isFull || isRegistered) ? null : onRegister,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      textStyle: const TextStyle(fontSize: 12.5),
                    ),
                    child: Text(isRegistered
                        ? 'مسجَّل ✓'
                        : (bootcamp.isFull ? 'مكتمل' : 'سجّل الآن')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
