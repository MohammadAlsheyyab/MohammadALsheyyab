import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/asset.dart';

class AssetCard extends StatelessWidget {
  final Asset asset;
  final VoidCallback? onBorrow;
  final VoidCallback? onCancelBooking;
  final bool isMyBooking;

  const AssetCard({
    super.key,
    required this.asset,
    this.onBorrow,
    this.onCancelBooking,
    this.isMyBooking = false,
  });

  Color _statusColor() {
    switch (asset.status) {
      case AssetStatus.available:
        return AppColors.success;
      case AssetStatus.borrowed:
        return AppColors.warning;
      case AssetStatus.reserved:
        return AppColors.primary;
      case AssetStatus.maintenance:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor();
    final showCancelButton = asset.status == AssetStatus.borrowed &&
        isMyBooking &&
        onCancelBooking != null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.devices_other_rounded,
                  color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(asset.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(asset.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12.5)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(asset.statusLabel,
                            style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(asset.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11)),
                      ),
                    ],
                  ),
                  if (isMyBooking && asset.bookingDateTime != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.event_available_rounded,
                            size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          'حجزك: ${DateFormat('d/M').format(asset.bookingDateTime!)} - ${DateFormat('h:mm a').format(asset.bookingDateTime!)}',
                          style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (asset.isAvailable && onBorrow != null)
              IconButton(
                onPressed: onBorrow,
                icon: const Icon(Icons.add_circle,
                    color: AppColors.primary, size: 26),
                tooltip: 'حجز الأصل',
              ),
            if (showCancelButton)
              IconButton(
                onPressed: onCancelBooking,
                icon: const Icon(Icons.cancel_rounded,
                    color: AppColors.danger, size: 26),
                tooltip: 'إلغاء الحجز',
              ),
          ],
        ),
      ),
    );
  }
}
