import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 首页快捷4按钮：主播 / 记录 / 实验室 / 发现
class HomeQuickEntryWidget extends StatelessWidget {
  const HomeQuickEntryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _QuickItem(icon: Icons.star, label: '主播'),
          _QuickItem(icon: Icons.history, label: '记录'),
          _QuickItem(icon: Icons.science_outlined, label: '实验室'),
          _QuickItem(icon: Icons.explore, label: '发现'),
        ],
      ),
    );
  }
}

class _QuickItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _QuickItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: AppSpacing.xs + 2),
            Text(label, style: const TextStyle(fontSize: AppFontSize.body)),
          ],
        ),
      ),
    );
  }
}
