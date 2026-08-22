import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 首页头部：头像(打开抽屉) + 搜索框 + 菜单图标
class HomeHeaderWidget extends StatelessWidget {
  final VoidCallback onAvatarTap;
  const HomeHeaderWidget({super.key, required this.onAvatarTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(child: _SearchBar()),
          _buildMenuIcon(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return InkWell(
      onTap: onAvatarTap,
      borderRadius: BorderRadius.circular(20),
      child: const CircleAvatar(
        radius: 20,
        backgroundColor: Color(0xFFDDDDDD),
        child: Icon(Icons.person, color: Colors.white),
      ),
    );
  }

  Widget _buildMenuIcon() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Icon(Icons.menu, color: AppColors.textPrimary),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F3),
        borderRadius: BorderRadius.circular(21),
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        children: const [
          Icon(Icons.search, color: AppColors.textSecondary, size: 20),
          SizedBox(width: AppSpacing.sm),
          Text('搜电影、电视剧', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
