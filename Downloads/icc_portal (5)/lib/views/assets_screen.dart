import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/asset.dart';
import '../models/notification_item.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/notification_view_model.dart';
import '../widgets/asset_card.dart';
import '../widgets/add_item_sheet.dart';

class AssetsScreen extends StatelessWidget {
  const AssetsScreen({super.key});

  void _openAddAssetSheet(BuildContext context) {
    final viewModel = context.read<AssetViewModel>();
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();
    final locationCtrl = TextEditingController();

    AddItemSheet.show(
      context: context,
      sheet: AddItemSheet(
        title: 'إضافة أصل جديد',
        submitLabel: 'إضافة الأصل',
        onSubmit: () {
          if (nameCtrl.text.trim().isEmpty) return;
          viewModel.addAsset(
            name: nameCtrl.text.trim(),
            description: descCtrl.text.trim(),
            category: categoryCtrl.text.trim().isEmpty
                ? 'أخرى'
                : categoryCtrl.text.trim(),
            location: locationCtrl.text.trim(),
          );
          context.read<NotificationViewModel>().addNotification(
                title: 'أصل جديد متاح',
                body: nameCtrl.text.trim(),
                type: AppNotificationType.system,
              );
          Navigator.of(context).pop();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'اسم الأصل *'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'الوصف'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: categoryCtrl,
              decoration: const InputDecoration(
                  labelText: 'الفئة (مثال: أجهزة، لوحات تطوير)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: locationCtrl,
              decoration: const InputDecoration(labelText: 'الموقع'),
            ),
          ],
        ),
      ),
    );
  }

  void _openBookingSheet(BuildContext context, Asset asset) {
    final viewModel = context.read<AssetViewModel>();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 10, minute: 0);

    AddItemSheet.show(
      context: context,
      sheet: StatefulBuilder(
        builder: (context, setState) {
          return AddItemSheet(
            title: 'حجز: ${asset.name}',
            submitLabel: 'تأكيد الحجز',
            onSubmit: () {
              final bookingDateTime = DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
                selectedTime.hour,
                selectedTime.minute,
              );

              viewModel.borrowAsset(
                  asset.id, AssetViewModel.currentUser, bookingDateTime);

              context
                  .read<NotificationViewModel>()
                  .scheduleAssetBookingReminders(
                    assetId: asset.id,
                    assetName: asset.name,
                    bookingDateTime: bookingDateTime,
                  );

              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text(
                        'تم الحجز! ستصلك تذكيرات قبل الموعد بيوم وفي وقته.')),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_rounded,
                      color: AppColors.primary),
                  title: const Text('تاريخ الحجز'),
                  subtitle: Text(
                      '${selectedDate.year}/${selectedDate.month}/${selectedDate.day}'),
                  trailing: const Icon(Icons.edit, size: 18),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.access_time_rounded,
                      color: AppColors.primary),
                  title: const Text('وقت الحجز'),
                  subtitle: Text(selectedTime.format(context)),
                  trailing: const Icon(Icons.edit, size: 18),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (picked != null) {
                      setState(() => selectedTime = picked);
                    }
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'ستصلك رسالة تذكير قبل الموعد بيوم كامل، وإشعار آخر في نفس يوم ووقت الحجز.',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmCancelBooking(BuildContext context, Asset asset) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إلغاء الحجز'),
        content: Text('هل تريد إلغاء حجزك لـ "${asset.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('تراجع'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<AssetViewModel>().cancelBooking(asset.id);
              context
                  .read<NotificationViewModel>()
                  .cancelAssetBookingReminders(asset.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم إلغاء الحجز.')),
              );
            },
            child: const Text('إلغاء الحجز'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AssetViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: viewModel.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = viewModel.categories[index];
                    final isSelected = category == viewModel.selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) => viewModel.filterByCategory(category),
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: viewModel.filteredAssets.isEmpty
                    ? const Center(child: Text('لا توجد أصول مطابقة'))
                    : RefreshIndicator(
                        onRefresh: viewModel.refresh,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 90, top: 4),
                          itemCount: viewModel.filteredAssets.length,
                          itemBuilder: (context, index) {
                            final asset = viewModel.filteredAssets[index];
                            return AssetCard(
                              asset: asset,
                              isMyBooking: asset.borrowedBy ==
                                  AssetViewModel.currentUser,
                              onBorrow: () => _openBookingSheet(context, asset),
                              onCancelBooking: () =>
                                  _confirmCancelBooking(context, asset),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddAssetSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة أصل'),
      ),
    );
  }
}
