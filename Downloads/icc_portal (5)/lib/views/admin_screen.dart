import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/asset_view_model.dart';
import '../viewmodels/bootcamp_view_model.dart';
import '../viewmodels/news_view_model.dart';
import '../models/asset.dart';
import '../widgets/admin_item_row.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          _StatsOverview(),
          Material(
            color: AppColors.surface,
            child: TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'الأصول'),
                Tab(text: 'الفعاليات'),
                Tab(text: 'الأخبار'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _AdminAssetsTab(),
                _AdminBootcampsTab(),
                _AdminNewsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsOverview extends StatelessWidget {
  const _StatsOverview();

  @override
  Widget build(BuildContext context) {
    return Consumer3<AssetViewModel, BootcampViewModel, NewsViewModel>(
      builder: (context, assetVm, bootcampVm, newsVm, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              _StatCard(
                label: 'الأصول المتاحة',
                value: '${assetVm.availableCount}/${assetVm.allAssets.length}',
                icon: Icons.devices_other_rounded,
                color: AppColors.success,
              ),
              const SizedBox(width: 10),
              _StatCard(
                label: 'الفعاليات',
                value: '${bootcampVm.allBootcamps.length}',
                icon: Icons.code_rounded,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 10),
              _StatCard(
                label: 'الأخبار',
                value: '${newsVm.allNews.length}',
                icon: Icons.campaign_rounded,
                color: AppColors.primary,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 2),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 10.5, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminAssetsTab extends StatelessWidget {
  const _AdminAssetsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<AssetViewModel>(
      builder: (context, viewModel, _) {
        final items = viewModel.allAssets;
        if (items.isEmpty) {
          return const Center(child: Text('لا توجد أصول مسجّلة'));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final asset = items[index];
            return AdminItemRow(
              title: asset.name,
              subtitle: '${asset.category} • ${asset.statusLabel}',
              leadingIcon: Icons.devices_other_rounded,
              leadingColor: asset.status == AssetStatus.available
                  ? AppColors.success
                  : AppColors.warning,
              onDelete: () => viewModel.deleteAsset(asset.id),
            );
          },
        );
      },
    );
  }
}

class _AdminBootcampsTab extends StatelessWidget {
  const _AdminBootcampsTab();

  void _showRegistrants(BuildContext context, BootcampViewModel viewModel,
      String bootcampTitle, String bootcampId) {
    final registrants = viewModel.registrantsFor(bootcampId);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('المسجَّلون في: $bootcampTitle',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ),
            Expanded(
              child: registrants.isEmpty
                  ? const Center(child: Text('لا يوجد مسجَّلون بعد'))
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: registrants.length,
                      itemBuilder: (context, index) {
                        final r = registrants[index];
                        return ListTile(
                          leading: const Icon(Icons.person_rounded,
                              color: AppColors.primary),
                          title: Text(r.fullName),
                          subtitle: Text('الرقم الجامعي: ${r.universityId}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BootcampViewModel>(
      builder: (context, viewModel, _) {
        final items = viewModel.allBootcamps;
        if (items.isEmpty) {
          return const Center(child: Text('لا توجد فعاليات مسجّلة'));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final bootcamp = items[index];
            return InkWell(
              onTap: () => _showRegistrants(
                  context, viewModel, bootcamp.title, bootcamp.id),
              child: AdminItemRow(
                title: bootcamp.title,
                subtitle:
                    '${bootcamp.typeLabel} • ${bootcamp.registeredCount}/${bootcamp.totalSeats} مسجَّل (اضغط لعرض القائمة)',
                leadingIcon: Icons.code_rounded,
                leadingColor: AppColors.secondary,
                onDelete: () => viewModel.deleteBootcamp(bootcamp.id),
              ),
            );
          },
        );
      },
    );
  }
}

class _AdminNewsTab extends StatelessWidget {
  const _AdminNewsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<NewsViewModel>(
      builder: (context, viewModel, _) {
        final items = viewModel.allNews;
        if (items.isEmpty) {
          return const Center(child: Text('لا توجد أخبار مسجّلة'));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final news = items[index];
            return AdminItemRow(
              title: news.title,
              subtitle: news.typeLabel + (news.isPinned ? ' • مثبَّت' : ''),
              leadingIcon: Icons.campaign_rounded,
              leadingColor: AppColors.primary,
              onDelete: () => viewModel.deleteNews(news.id),
            );
          },
        );
      },
    );
  }
}
