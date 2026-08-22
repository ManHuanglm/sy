import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/models/vod_detail_model.dart';
import 'package:free_video/pages/home/widgets/home_banner_widget.dart';
import 'package:free_video/pages/home/widgets/home_movie_grid_widget.dart';
import 'package:free_video/pages/home/widgets/home_quick_entry_widget.dart';
import 'package:free_video/pages/home/widgets/home_tab_bar_widget.dart';
import 'package:free_video/pages/search/search_page.dart';
import 'package:free_video/providers/vod_cms_provider.dart';
import 'package:free_video/widgets/common/app_header_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  final VoidCallback? onAvatarTap;
  final VoidCallback? onMenuTap;

  const HomePage({
    super.key,
    this.onAvatarTap,
    this.onMenuTap,
  });

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _currentTab = 0;

  void _onTabTap(int index) {
    setState(() => _currentTab = index);
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(homeCategoriesProvider);

    return categoriesAsync.when(
      loading: () => const _HomeSkeleton(),
      error: (e, _) => _HomeError(
        msg: '$e',
        onRetry: () => ref.invalidate(homeCategoriesProvider),
      ),
      data: (categories) {
        final safeIdx = _currentTab.clamp(0, categories.length - 1);
        final current = categories[safeIdx];
        final tabs = categories.map((c) => c.typeName).toList();
        final arg = HomeTabArg(current.typeId, current.typeName);
        return _buildBody(tabs, arg, safeIdx);
      },
    );
  }

  Widget _buildBody(List<String> tabs, HomeTabArg arg, int currentIdx) {
    return SafeArea(
      top: true,
      bottom: false,
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  AppHeaderWidget(
                    searchHint: '请输入影视名称',
                    searchType: SearchType.video,
                    onAvatarTap: widget.onAvatarTap,
                    onMenuTap: widget.onMenuTap,
                  ),
                  const HomeBannerWidget(),
                  const HomeQuickEntryWidget(),
                  HomeTabBarWidget(
                    tabs: tabs,
                    current: currentIdx,
                    onTap: _onTabTap,
                  ),
                ],
              ),
            ),
          ];
        },
        body: HomeMovieGridWidget(tabArg: arg),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _HomeError extends StatelessWidget {
  final String msg;
  final VoidCallback onRetry;
  const _HomeError({required this.msg, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('加载失败：$msg'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}
