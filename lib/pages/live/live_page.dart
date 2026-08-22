import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/models/anchor_model.dart';
import 'package:free_video/providers/live_provider.dart';
import 'package:free_video/widgets/common/app_header_widget.dart';
import 'package:free_video/pages/search/search_page.dart';

/// 直播页（底部导航 tab）：搜索框 + Tab + 主播网格
/// 通过 anchorListProvider 获取数据（规范第五条：Widget→Provider→Repository）
class LivePage extends ConsumerStatefulWidget {
  final VoidCallback? onAvatarTap;
  final VoidCallback? onMenuTap;
  const LivePage({super.key, this.onAvatarTap, this.onMenuTap});

  @override
  ConsumerState<LivePage> createState() => _LivePageState();
}

class _LivePageState extends ConsumerState<LivePage> {
  int _currentTab = 0;
  final List<String> _tabs = const ['推荐', '英雄联盟', '王者荣耀', '穿越火线'];

  void _onTabTap(int i) => setState(() => _currentTab = i);

  @override
  Widget build(BuildContext context) {
    final anchorsAsync = ref.watch(anchorListProvider(_currentTab));
    return SafeArea(
      child: Column(
        children: [
          AppHeaderWidget(
            onAvatarTap: widget.onAvatarTap,
            onMenuTap: widget.onMenuTap,
            searchHint: '请输入直播、主播名称',
            searchType: SearchType.live,
          ),
          _buildTabs(),
          Expanded(
            child: anchorsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('加载失败：$e')),
              data: (anchors) => anchors.isEmpty
                  ? const Center(child: Text('暂无主播'))
                  : _AnchorGrid(anchors: anchors),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: _tabs.length,
        itemBuilder: (_, i) {
          final active = i == _currentTab;
          return InkWell(
            onTap: () => _onTabTap(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              alignment: Alignment.center,
              child: Text(
                _tabs[i],
                style: TextStyle(
                  fontSize: AppFontSize.titleMedium,
                  color: active ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: active ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AnchorGrid extends StatelessWidget {
  final List<AnchorModel> anchors;
  const _AnchorGrid({required this.anchors});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.75,
      ),
      itemCount: anchors.length,
      itemBuilder: (_, i) => _AnchorCard(anchor: anchors[i]),
    );
  }
}

class _AnchorCard extends StatelessWidget {
  final AnchorModel anchor;
  const _AnchorCard({required this.anchor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFCCCCCC),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              Positioned(
                bottom: 6,
                left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.mask,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    '${anchor.viewers} 观看',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(anchor.name, style: const TextStyle(fontSize: AppFontSize.body)),
      ],
    );
  }
}
