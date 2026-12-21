import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/news.dart';
import '../models/notification_item.dart';
import '../viewmodels/news_view_model.dart';
import '../viewmodels/notification_view_model.dart';
import '../widgets/news_card.dart';
import '../widgets/add_item_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openAddNewsSheet(BuildContext context) {
    final viewModel = context.read<NewsViewModel>();
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    NewsType selectedType = NewsType.announcement;
    bool isPinned = false;

    AddItemSheet.show(
      context: context,
      sheet: StatefulBuilder(
        builder: (context, setState) {
          return AddItemSheet(
            title: 'إضافة خبر/إعلان',
            submitLabel: 'نشر الخبر',
            onSubmit: () {
              if (titleCtrl.text.trim().isEmpty) return;
              viewModel.addNews(
                title: titleCtrl.text.trim(),
                content: contentCtrl.text.trim(),
                type: selectedType,
                isPinned: isPinned,
              );
              context.read<NotificationViewModel>().addNotification(
                    title: 'خبر جديد من النادي',
                    body: titleCtrl.text.trim(),
                    type: AppNotificationType.announcement,
                  );
              Navigator.of(context).pop();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'عنوان الخبر *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'التفاصيل'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: NewsType.values.map((type) {
                    final label = switch (type) {
                      NewsType.announcement => 'إعلان',
                      NewsType.event => 'فعالية',
                      NewsType.achievement => 'إنجاز',
                    };
                    return ChoiceChip(
                      label: Text(label),
                      selected: selectedType == type,
                      onSelected: (_) => setState(() => selectedType = type),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تثبيت الخبر في الأعلى'),
                  value: isPinned,
                  onChanged: (val) => setState(() => isPinned = val),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<NewsViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.newsFeed.isEmpty) {
            return const Center(child: Text('لا توجد أخبار حاليًا'));
          }

          return RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 90, top: 8),
              itemCount: viewModel.newsFeed.length,
              itemBuilder: (context, index) =>
                  NewsCard(news: viewModel.newsFeed[index]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddNewsSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة خبر'),
      ),
    );
  }
}
