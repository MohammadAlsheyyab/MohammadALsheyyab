import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../models/major.dart';
import '../../viewmodels/education_view_model.dart';
import '../../widgets/add_item_sheet.dart';
import 'resources_screen.dart';

class SubjectsScreen extends StatelessWidget {
  final Major major;

  const SubjectsScreen({super.key, required this.major});

  void _openAddSubjectSheet(BuildContext context) {
    final viewModel = context.read<EducationViewModel>();
    final nameCtrl = TextEditingController();

    AddItemSheet.show(
      context: context,
      sheet: AddItemSheet(
        title: 'إضافة مادة جديدة',
        submitLabel: 'إضافة المادة',
        onSubmit: () {
          if (nameCtrl.text.trim().isEmpty) return;
          viewModel.addSubject(major.id, nameCtrl.text.trim());
          Navigator.of(context).pop();
        },
        child: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'اسم المادة *'),
        ),
      ),
    );
  }

  void _confirmDeleteSubject(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
            'هل تريد حذف مادة "$name"؟ سيتم حذف كل مصادرها التعليمية أيضًا.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<EducationViewModel>().deleteSubject(id);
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
      appBar: AppBar(title: Text(major.name)),
      body: Consumer<EducationViewModel>(
        builder: (context, viewModel, _) {
          final subjects = viewModel.subjectsForMajor(major.id);

          if (subjects.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا توجد مواد مضافة لهذا التخصص بعد.\nاضغط + لإضافة أول مادة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 12, bottom: 90),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final subject = subjects[index];
              final resourceCount =
                  viewModel.resourcesForSubject(subject.id).length;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ResourcesScreen(subject: subject),
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor:
                        AppColors.secondary.withValues(alpha: 0.12),
                    child: const Icon(Icons.menu_book_rounded,
                        color: AppColors.secondary),
                  ),
                  title: Text(subject.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('$resourceCount مصدر تعليمي',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.danger, size: 20),
                        onPressed: () => _confirmDeleteSubject(
                            context, subject.id, subject.name),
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
        onPressed: () => _openAddSubjectSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة مادة'),
      ),
    );
  }
}
