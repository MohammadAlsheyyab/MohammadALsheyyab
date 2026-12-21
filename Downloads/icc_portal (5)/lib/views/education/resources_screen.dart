import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../../models/subject.dart';
import '../../viewmodels/education_view_model.dart';
import '../../widgets/add_item_sheet.dart';

class ResourcesScreen extends StatelessWidget {
  final Subject subject;

  const ResourcesScreen({super.key, required this.subject});

  void _openAddResourceSheet(BuildContext context) {
    final viewModel = context.read<EducationViewModel>();
    final nameCtrl = TextEditingController();
    final linkCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    AddItemSheet.show(
      context: context,
      sheet: AddItemSheet(
        title: 'إضافة مصدر تعليمي',
        submitLabel: 'إضافة المصدر',
        onSubmit: () {
          if (!(formKey.currentState?.validate() ?? false)) return;
          viewModel.addResource(
              subject.id, nameCtrl.text.trim(), linkCtrl.text.trim());
          Navigator.of(context).pop();
        },
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم المصدر التعليمي *',
                  hintText: 'مثال: شرح محاضرة 3 - د. سامر',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: linkCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'رابط درايف *',
                  hintText: 'https://drive.google.com/...',
                ),
                validator: (v) {
                  final value = (v ?? '').trim();
                  final uri = Uri.tryParse(value);
                  if (value.isEmpty ||
                      uri == null ||
                      !(uri.isScheme('HTTP') || uri.isScheme('HTTPS'))) {
                    return 'الرجاء إدخال رابط صحيح (يبدأ بـ https://)';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLink(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر فتح الرابط.')),
        );
      }
    }
  }

  void _confirmDeleteResource(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف مصدر "$name"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<EducationViewModel>().deleteResource(id);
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
      appBar: AppBar(title: Text(subject.name)),
      body: Consumer<EducationViewModel>(
        builder: (context, viewModel, _) {
          final resources = viewModel.resourcesForSubject(subject.id);

          if (resources.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا توجد مصادر تعليمية لهذه المادة بعد.\nاضغط + لإضافة أول مصدر.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 12, bottom: 90),
            itemCount: resources.length,
            itemBuilder: (context, index) {
              final resource = resources[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.warning.withValues(alpha: 0.12),
                    child: const Icon(Icons.picture_as_pdf_rounded,
                        color: AppColors.warning),
                  ),
                  title: Text(resource.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  subtitle: Text(resource.driveLink,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary)),
                  onTap: () => _openLink(context, resource.driveLink),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.open_in_new_rounded,
                            color: AppColors.primary, size: 20),
                        onPressed: () => _openLink(context, resource.driveLink),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.danger, size: 20),
                        onPressed: () => _confirmDeleteResource(
                            context, resource.id, resource.name),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddResourceSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة مصدر'),
      ),
    );
  }
}
