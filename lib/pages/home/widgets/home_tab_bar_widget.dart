import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 首页 Tab 分类：电影 / 电视剧 / 综艺 / 动漫
class HomeTabBarWidget extends StatelessWidget {
  final List<String> tabs;
  final int current;
  final ValueChanged<int> onTap;
  const HomeTabBarWidget({
    super.key,
    required this.tabs,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: List.generate(tabs.length, (i) => _buildTab(i)),
        ),
      ),
    );
  }

  Widget _buildTab(int i) {
    final active = i == current;
    return InkWell(
      onTap: () => onTap(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm + 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tabs[i],
              style: TextStyle(
                fontSize: AppFontSize.titleMedium,
                color: active ? AppColors.primary : AppColors.textSecondary,
                fontWeight: active ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 24,
              height: 2,
              color: active ? AppColors.primary : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}
