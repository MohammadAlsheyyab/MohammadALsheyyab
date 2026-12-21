import 'package:flutter/material.dart';

import '../core/app_colors.dart';

class AboutTeamScreen extends StatelessWidget {
  const AboutTeamScreen({super.key});

  static const List<_TeamSection> _sections = [
    _TeamSection(
      emoji: '🎨',
      title: 'القسم الإعلامي',
      description: 'مسؤول عن صناعة المحتوى، وتغطية الفعاليات إعلاميًا.',
      color: AppColors.secondary,
    ),
    _TeamSection(
      emoji: '🤝',
      title: 'قسم العلاقات العامة',
      description:
          'يتولى التواصل مع الجهات الخارجية، تنظيم الشراكات والتعاونات والتواصل مع الرعاة، وتمثيل الفريق بصورة رسمية.',
      color: AppColors.primary,
    ),
    _TeamSection(
      emoji: '🎮',
      title: 'قسم الألعاب الإلكترونية (E-Sport)',
      description:
          'يهتم بتنظيم البطولات، إدارة الفرق، وخلق بيئة تنافسية للطلبة المهتمين بالألعاب الإلكترونية.',
      color: AppColors.success,
    ),
    _TeamSection(
      emoji: '📦',
      title: 'قسم اللوجستيات',
      description:
          'مسؤول عن تجهيز وتنظيم الفعاليات، إدارة المعدات، وضمان سير الأنشطة بشكل منظّم وفعّال.',
      color: AppColors.warning,
    ),
    _TeamSection(
      emoji: '🧭',
      title: 'قسم الإرشاد',
      description:
          'يهتم بمساعدة الطلبة الجدد، تقديم الإرشاد الأكاديمي والتنظيمي، وتسهيل اندماجهم بالحياة الجامعية وأنشطة الفريق.',
      color: AppColors.danger,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عن الفريق')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SizedBox(height: 24),
          Center(
            child: Image.asset(
              'assets/images/icc_logo_full.png',
              width: 220,
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أهلاً بك 👋',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  'ICC_JUST (فريق الحوسبة والابتكار) هو مجتمع طلابي يهدف إلى '
                  'تطوير المهارات التقنية والقيادية لدى الطلبة، ويوفّر بيئة '
                  'محفّزة للعمل الجماعي والإبداع 🚀',
                  style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppColors.textSecondary),
                ),
                SizedBox(height: 10),
                Text(
                  'إذا كان لديك شغف بالتكنولوجيا، الإعلام، تنظيم الفعاليات أو '
                  'الألعاب الإلكترونية، فهذه فرصتك لتكون جزءًا من فريق مميز.',
                  style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppColors.textSecondary),
                ),
                SizedBox(height: 20),
                Text(
                  '🔹 أقسام الفريق',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ..._sections.map((section) => _TeamSectionCard(section: section)),
        ],
      ),
    );
  }
}

class _TeamSection {
  final String emoji;
  final String title;
  final String description;
  final Color color;

  const _TeamSection({
    required this.emoji,
    required this.title,
    required this.description,
    required this.color,
  });
}

class _TeamSectionCard extends StatelessWidget {
  final _TeamSection section;
  const _TeamSectionCard({required this.section});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: section.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(section.emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14.5)),
                  const SizedBox(height: 4),
                  Text(section.description,
                      style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
