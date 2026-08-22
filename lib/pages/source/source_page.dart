import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/core/utils/toast_util.dart';
import 'package:free_video/models/source_model.dart';
import 'package:free_video/providers/source_provider.dart';
import 'package:free_video/widgets/common/app_dialog.dart';

/// 站源规则页：推荐/自定义 Tab + 站源列表 + 导入导出/订阅弹窗
class SourcePage extends ConsumerStatefulWidget {
  const SourcePage({super.key});

  @override
  ConsumerState<SourcePage> createState() => _SourcePageState();
}

class _SourcePageState extends ConsumerState<SourcePage> {
  int _currentTab = 0;
  final List<String> _tabs = const ['推荐', '自定义'];

  void _onTabTap(int i) => setState(() => _currentTab = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('站源规则'),
        leading: const BackButton(),
        actions: [
          TextButton(
              onPressed: _onUpdate, child: const Text('更新')),
          TextButton(
              onPressed: () => _showSubscribe(context),
              child: const Text('订阅')),
          PopupMenuButton<String>(
            onSelected: _onMoreSelected,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'refresh', child: Text('刷新列表')),
              PopupMenuItem(value: 'parse', child: Text('解析源管理')),
              PopupMenuItem(value: 'about', child: Text('关于站源')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTabs(),
          Expanded(child: _buildBody()),
          _buildActions(context),
        ],
      ),
    );
  }

  void _onUpdate() {
    if (_currentTab == 0) {
      ref.invalidate(recommendedSitesProvider);
    } else {
      ref.invalidate(customSitesProvider);
    }
    ToastUtil.show('已刷新');
  }

  void _onMoreSelected(String v) {
    switch (v) {
      case 'refresh':
        _onUpdate();
        break;
      case 'parse':
        _showParseList(context);
        break;
      case 'about':
        ToastUtil.show('共 70+ 站源，持续更新中');
        break;
    }
  }

  Widget _buildTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: List.generate(_tabs.length, (i) => _buildTab(i)),
      ),
    );
  }

  Widget _buildTab(int i) {
    final active = i == _currentTab;
    return InkWell(
      onTap: () => _onTabTap(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.sm + 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _tabs[i],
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

  Widget _buildBody() {
    final provider = _currentTab == 0
        ? recommendedSitesProvider
        : customSitesProvider;
    final async = ref.watch(provider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('加载失败：$e')),
      data: (list) => list.isEmpty
          ? const Center(child: Text('暂无数据'))
          : _buildList(list),
    );
  }

  Widget _buildList(List<SourceSiteModel> list) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      itemCount: list.length,
      separatorBuilder: (_, __) =>
          const Divider(color: AppColors.divider, height: 1, indent: 4),
      itemBuilder: (_, i) => _SourceItemTile(site: list[i]),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showImport(context),
              child: const Text('导入/导出'),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showSubscribe(context),
              child: const Text('订阅'),
            ),
          ),
        ],
      ),
    );
  }

  void _showImport(BuildContext context) {
    AppDialog.show(
      context,
      title: '导入站源',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            dense: true,
            title: const Text('导出全部站源'),
            onTap: () {
              Navigator.pop(context);
              ToastUtil.success('已导出');
            },
          ),
          ListTile(
            dense: true,
            title: const Text('删除全部站源'),
            onTap: () {
              Navigator.pop(context);
              ToastUtil.warning('已删除全部');
            },
          ),
        ],
      ),
      actions: const [DialogAction.primary('关闭')],
    );
  }

  void _showSubscribe(BuildContext context) {
    AppDialog.show(
      context,
      title: '站源订阅',
      content: const TextField(
        decoration: InputDecoration(
          hintText: '输入站源的网络地址或 JSON 数据',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        const DialogAction.cancel('取消'),
        DialogAction.primary('导入', onTap: () => ToastUtil.success('导入成功')),
      ],
    );
  }

  void _showParseList(BuildContext context) {
    final async = ref.read(parseSourcesProvider.future);
    AppDialog.show(
      context,
      title: '解析源',
      content: SizedBox(
        width: double.maxFinite,
        height: 320,
        child: FutureBuilder<List<ParseSourceModel>>(
          future: async,
          builder: (_, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snap.data ?? [];
            return ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) =>
                  const Divider(color: AppColors.divider, height: 1),
              itemBuilder: (_, i) => ListTile(
                dense: true,
                title: Text(list[i].url,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                leading: const Icon(Icons.link, size: 18),
              ),
            );
          },
        ),
      ),
      actions: const [DialogAction.primary('关闭')],
    );
  }
}

/// 单个站源列表项：对应参考设计
/// [类型标签]  名称
///            版本号: xxxxxx          [已添加]
class _SourceItemTile extends StatelessWidget {
  final SourceSiteModel site;
  const _SourceItemTile({required this.site});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => ToastUtil.show(site.name),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TypeTag(label: site.typeLabel, color: Color(site.typeLabelColor)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    site.name,
                    style: const TextStyle(
                      fontSize: AppFontSize.titleMedium,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '版本号: ${site.version}',
                    style: const TextStyle(
                      fontSize: AppFontSize.caption,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            _AddedBadge(added: site.added),
          ],
        ),
      ),
    );
  }
}

/// 类型小标签：free / CMS / 直播 等
class _TypeTag extends StatelessWidget {
  final String label;
  final Color color;
  const _TypeTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 已添加 / 添加 状态徽标
class _AddedBadge extends StatelessWidget {
  final bool added;
  const _AddedBadge({required this.added});

  @override
  Widget build(BuildContext context) {
    if (added) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: AppColors.textSecondary),
        ),
        child: const Text(
          '已添加',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppFontSize.caption,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        color: AppColors.primary,
      ),
      child: const Text(
        '添加',
        style: TextStyle(
          color: Colors.white,
          fontSize: AppFontSize.caption,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
