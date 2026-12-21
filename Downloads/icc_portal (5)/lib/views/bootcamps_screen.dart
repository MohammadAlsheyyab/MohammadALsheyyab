import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/bootcamp.dart';
import '../models/notification_item.dart';
import '../viewmodels/bootcamp_view_model.dart';
import '../viewmodels/notification_view_model.dart';
import '../widgets/bootcamp_card.dart';
import '../widgets/add_item_sheet.dart';

class BootcampsScreen extends StatelessWidget {
  const BootcampsScreen({super.key});

  void _openAddBootcampSheet(BuildContext context) {
    final viewModel = context.read<BootcampViewModel>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final seatsCtrl = TextEditingController(text: '20');
    BootcampType selectedType = BootcampType.bootcamp;

    AddItemSheet.show(
      context: context,
      sheet: StatefulBuilder(
        builder: (context, setState) {
          return AddItemSheet(
            title: 'إضافة فعالية جديدة',
            submitLabel: 'إضافة الفعالية',
            onSubmit: () {
              if (titleCtrl.text.trim().isEmpty) return;
              final seats = int.tryParse(seatsCtrl.text.trim()) ?? 20;
              final now = DateTime.now();
              viewModel.addBootcamp(
                title: titleCtrl.text.trim(),
                description: descCtrl.text.trim(),
                type: selectedType,
                startDate: now.add(const Duration(days: 3)),
                endDate: now.add(const Duration(days: 4)),
                location: locationCtrl.text.trim(),
                totalSeats: seats,
              );
              context.read<NotificationViewModel>().addNotification(
                    title: 'فعالية جديدة أُضيفت',
                    body: titleCtrl.text.trim(),
                    type: AppNotificationType.system,
                  );
              Navigator.of(context).pop();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration:
                      const InputDecoration(labelText: 'عنوان الفعالية *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'الوصف'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: BootcampType.values.map((type) {
                    final tempBootcamp = Bootcamp(
                      id: '',
                      title: '',
                      description: '',
                      type: type,
                      startDate: DateTime.now(),
                      endDate: DateTime.now(),
                      location: '',
                      totalSeats: 1,
                      registeredCount: 0,
                      imageUrl: '',
                    );
                    return ChoiceChip(
                      label: Text(tempBootcamp.typeLabel),
                      selected: selectedType == type,
                      onSelected: (_) => setState(() => selectedType = type),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'المكان'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: seatsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'عدد المقاعد'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openRegistrationSheet(BuildContext context, Bootcamp bootcamp) {
    final viewModel = context.read<BootcampViewModel>();
    final nameCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? errorText;

    AddItemSheet.show(
      context: context,
      sheet: StatefulBuilder(
        builder: (context, setState) {
          return AddItemSheet(
            title: 'التسجيل في: ${bootcamp.title}',
            submitLabel: 'تأكيد التسجيل',
            onSubmit: () {
              if (!(formKey.currentState?.validate() ?? false)) return;

              final result = viewModel.registerToBootcamp(
                bootcampId: bootcamp.id,
                fullName: nameCtrl.text,
                universityId: idCtrl.text,
              );

              switch (result) {
                case RegistrationResult.success:
                  context.read<NotificationViewModel>().addNotification(
                        title: 'تم تسجيلك بنجاح ✅',
                        body: 'تم تسجيلك في "${bootcamp.title}"',
                        type: AppNotificationType.system,
                      );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تسجيلك بنجاح 🎉')),
                  );
                  break;
                case RegistrationResult.bootcampFull:
                  setState(() => errorText = 'عذرًا، اكتمل عدد المقاعد.');
                  break;
                case RegistrationResult.alreadyRegistered:
                  setState(
                      () => errorText = 'أنت مسجَّل مسبقًا في هذه الفعالية.');
                  break;
                case RegistrationResult.invalidFullName:
                  setState(() => errorText =
                      'الرجاء إدخال الاسم الثلاثي كاملًا (3 كلمات).');
                  break;
                case RegistrationResult.invalidUniversityId:
                  setState(() =>
                      errorText = 'الرجاء إدخال رقم جامعي صحيح (أرقام فقط).');
                  break;
                case RegistrationResult.notFound:
                  setState(() => errorText = 'حدث خطأ، الفعالية غير موجودة.');
                  break;
              }
            },
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الثلاثي *',
                      hintText: 'مثال: أحمد محمد الزعبي',
                    ),
                    validator: (value) {
                      final parts = (value ?? '')
                          .trim()
                          .split(RegExp(r'\s+'))
                          .where((p) => p.length >= 2)
                          .toList();
                      if (parts.length < 3) {
                        return 'يجب إدخال الاسم الثلاثي كاملًا';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: idCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'الرقم الجامعي *',
                      hintText: 'مثال: 210123',
                      counterText: '',
                    ),
                    validator: (value) {
                      final trimmed = (value ?? '').trim();
                      if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
                        return 'الرقم الجامعي يجب أن يكون 6 أرقام بالضبط';
                      }
                      return null;
                    },
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(errorText!,
                        style: const TextStyle(
                            color: AppColors.danger, fontSize: 12.5)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<BootcampViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _typeChip(context, viewModel, null, 'الكل'),
                    const SizedBox(width: 8),
                    _typeChip(
                        context, viewModel, BootcampType.bootcamp, 'معسكرات'),
                    const SizedBox(width: 8),
                    _typeChip(context, viewModel, BootcampType.hackathon,
                        'هاكاثونات'),
                    const SizedBox(width: 8),
                    _typeChip(
                        context, viewModel, BootcampType.workshop, 'ورشات'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: viewModel.filteredBootcamps.isEmpty
                    ? const Center(child: Text('لا توجد فعاليات مطابقة'))
                    : RefreshIndicator(
                        onRefresh: viewModel.refresh,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 90, top: 4),
                          itemCount: viewModel.filteredBootcamps.length,
                          itemBuilder: (context, index) {
                            final bootcamp = viewModel.filteredBootcamps[index];
                            return BootcampCard(
                              bootcamp: bootcamp,
                              isRegistered: viewModel.isRegistered(bootcamp.id),
                              onRegister: () =>
                                  _openRegistrationSheet(context, bootcamp),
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
        onPressed: () => _openAddBootcampSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة فعالية'),
      ),
    );
  }

  Widget _typeChip(BuildContext context, BootcampViewModel viewModel,
      BootcampType? type, String label) {
    final isSelected = viewModel.selectedType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => viewModel.filterByType(type),
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
