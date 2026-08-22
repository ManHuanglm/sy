import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/models/channel_model.dart';
import 'package:free_video/providers/tv_provider.dart';
import 'package:free_video/widgets/common/app_header_widget.dart';
import 'package:free_video/pages/search/search_page.dart';

/// 电视 IPTV 页（底部导航 tab）：搜索框 + Tab + 频道列表
/// 通过 channelListProvider 获取数据
class TvPage extends ConsumerStatefulWidget {
  final VoidCallback? onAvatarTap;
  final VoidCallback? onMenuTap;
  const TvPage({super.key, this.onAvatarTap, this.onMenuTap});

  @override
  ConsumerState<TvPage> createState() => _TvPageState();
}

class _TvPageState extends ConsumerState<TvPage> {
  int _currentTab = 0;
  final List<String> _tabs = const ['央视', '卫视', '港澳台', '影视体育'];

  void _onTabTap(int i) => setState(() => _currentTab = i);

  @override
  Widget build(BuildContext context) {
    final channelsAsync = ref.watch(channelListProvider(_currentTab));
    return SafeArea(
      child: Column(
        children: [
          AppHeaderWidget(
            onAvatarTap: widget.onAvatarTap,
            onMenuTap: widget.onMenuTap,
            searchHint: '请输入电视台名称',
            searchType: SearchType.tv,
          ),
          _buildTabs(),
          Expanded(
            child: channelsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('加载失败：$e')),
              data: (channels) => channels.isEmpty
                  ? const Center(child: Text('暂无频道'))
                  : _ChannelList(channels: channels),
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

class _ChannelList extends StatelessWidget {
  final List<ChannelModel> channels;
  const _ChannelList({required this.channels});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: channels.length,
      separatorBuilder: (_, __) =>
          const Divider(color: AppColors.divider, height: 1),
      itemBuilder: (_, i) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.tv, color: AppColors.textSecondary),
        title: Text(channels[i].name),
        trailing:
            const Icon(Icons.play_circle_outline, color: AppColors.primary),
        onTap: () {},
      ),
    );
  }
}
