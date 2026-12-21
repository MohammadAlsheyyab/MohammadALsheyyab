import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/theme_view_model.dart';
import 'about_team_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          const _SectionLabel(text: 'المظهر'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Consumer<ThemeViewModel>(
              builder: (context, themeVm, _) {
                return SwitchListTile(
                  title: const Text('الوضع الداكن'),
                  subtitle: Text(themeVm.isDarkMode
                      ? 'مفعّل حاليًا 🌙'
                      : 'مطفأ حاليًا ☀️'),
                  value: themeVm.isDarkMode,
                  onChanged: themeVm.toggleTheme,
                  secondary: Icon(
                    themeVm.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: AppColors.primary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel(text: 'حول'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: ListTile(
              leading:
                  const Icon(Icons.groups_rounded, color: AppColors.primary),
              title: const Text('عن الفريق'),
              subtitle: const Text('نبذة عن ICC_JUST وأقسامه'),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AboutTeamScreen()),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            margin: EdgeInsets.symmetric(horizontal: 16),
            child: ListTile(
              leading:
                  Icon(Icons.info_outline_rounded, color: AppColors.primary),
              title: Text('إصدار التطبيق'),
              subtitle: Text('ICC Portal 1.0.0'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 20, left: 20, bottom: 8, top: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
