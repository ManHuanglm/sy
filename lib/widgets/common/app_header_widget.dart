import 'package:flutter/material.dart';
import 'package:free_video/app/app_routes.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/pages/search/search_page.dart';

class AppHeaderWidget extends StatelessWidget {
  final VoidCallback? onAvatarTap;
  final String searchHint;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onMenuTap;
  final SearchType searchType;

  const AppHeaderWidget({
    super.key,
    this.onAvatarTap,
    this.searchHint = '搜电影、电视剧',
    this.onSearchSubmitted,
    this.onMenuTap,
    this.searchType = SearchType.video,
  });

  String get _typeName {
    switch (searchType) {
      case SearchType.video:
        return 'video';
      case SearchType.live:
        return 'live';
      case SearchType.tv:
        return 'tv';
    }
  }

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
          Expanded(
            child: _SearchBar(
              hintText: searchHint,
              typeName: _typeName,
              onSubmitted: (kw) {
                if (kw.trim().isEmpty) return;
                if (onSearchSubmitted != null) {
                  onSearchSubmitted!(kw);
                } else {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.search,
                    arguments: {'keyword': kw.trim(), 'type': _typeName},
                  );
                }
              },
            ),
          ),
          _buildMenuIcon(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return GestureDetector(
      onTap: onAvatarTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFDDDDDD),
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/icons/ic_logo.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.person, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuIcon() {
    return InkWell(
      onTap: onMenuTap,
      borderRadius: BorderRadius.circular(20),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Icon(Icons.menu, color: AppColors.textPrimary),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  final String hintText;
  final String typeName;
  final ValueChanged<String>? onSubmitted;
  const _SearchBar({required this.hintText, required this.typeName, this.onSubmitted});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToSearch() {
    if (_isNavigating) return;
    _isNavigating = true;
    Navigator.pushNamed(
      context,
      AppRoutes.search,
      arguments: {'keyword': '', 'type': widget.typeName},
    ).then((_) {
      _isNavigating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _navigateToSearch,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F1F3),
          borderRadius: BorderRadius.circular(21),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                widget.hintText,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppFontSize.body,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
