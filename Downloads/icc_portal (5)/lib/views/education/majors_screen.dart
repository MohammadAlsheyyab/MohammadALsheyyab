import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../viewmodels/education_view_model.dart';
import '../../widgets/add_item_sheet.dart';
import 'subjects_screen.dart';

class MajorsScreen extends StatelessWidget {
  const MajorsScreen({super.key});

  void _openAddMajorSheet(BuildContext context) {
    final viewModel = context.read<EducationViewModel>();
    final nameCtrl = TextEditingController();

    AddItemSheet.show(
      context: context,
      sheet: AddItemSheet(
        title: 'إضافة تخصص جديد',
        submitLabel: 'إضافة التخصص',
        onSubmit: () {
          if (nameCtrl.text.trim().isEmpty) return;
          viewModel.addMajor(nameCtrl.text.trim());
          Navigator.of(context).pop();
        },
        child: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'اسم التخصص *'),
        ),
      ),
    );
  }

  void _confirmDeleteMajor(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل تريد حذف تخصص "$name"؟ سيتم حذف كل مواده ومصادره التعليمية أيضًا.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<EducationViewModel>().deleteMajor(id);
              Navigator.of(ctx).pop();
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<EducationViewModel>(
        builder: (context, viewModel, _) {
          final majors = viewModel.majors;

          if (majors.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا توجد تخصصات مضافة بعد.\nاضغط + لإضافة أول تخصص.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 12, bottom: 90),
            itemCount: majors.length,
            itemBuilder: (context, index) {
              final major = majors[index];
              final subjectCount = viewModel.subjectsForMajor(major.id).length;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SubjectsScreen(major: major),
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: const Icon(Icons.school_rounded,
                        color: AppColors.primary),
                  ),
                  title: Text(major.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('$subjectCount مادة',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.danger, size: 20),
                        onPressed: () =>
                            _confirmDeleteMajor(context, major.id, major.name),
                      ),
                      const Icon(Icons.chevron_left_rounded,
                          color: AppColors.textSecondary),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddMajorSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة تخصص'),
      ),
    );
  }
}
