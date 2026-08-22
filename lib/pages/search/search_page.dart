import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/models/anchor_model.dart';
import 'package:free_video/models/channel_model.dart';
import 'package:free_video/providers/search_provider.dart';
import 'package:free_video/repositories/vod_cms_repository.dart';

enum SearchType { video, live, tv }

class SearchPage extends ConsumerStatefulWidget {
  final String? initialKeyword;
  final SearchType initialType;
  const SearchPage({
    super.key,
    this.initialKeyword,
    this.initialType = SearchType.video,
  });

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final TextEditingController _controller;
  late SearchType _type;
  String _keyword = '';
  final List<String> _history = [];
  int _selectedSourceIndex = 0;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _keyword = widget.initialKeyword ?? '';
    _controller = TextEditingController(text: _keyword);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _hintText {
    switch (_type) {
      case SearchType.video:
        return '请输入电影、电视剧名称';
      case SearchType.live:
        return '请输入直播、主播名称';
      case SearchType.tv:
        return '请输入电视台名称';
    }
  }

  List<String> get _hotWords {
    switch (_type) {
      case SearchType.video:
        return kHotSearchWords;
      case SearchType.live:
        return kHotLiveWords;
      case SearchType.tv:
        return kHotTvWords;
    }
  }

  String get _sectionTitle {
    switch (_type) {
      case SearchType.video:
        return '热门搜索';
      case SearchType.live:
        return '热门搜索';
      case SearchType.tv:
        return '热门搜索';
    }
  }

  void _doSearch(String kw) {
    final trimmed = kw.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _keyword = trimmed;
      _selectedSourceIndex = 0;
      if (!_history.contains(trimmed)) {
        _history.insert(0, trimmed);
        if (_history.length > 20) _history.removeLast();
      }
    });
    LoggerUtil.d('Search($_type): $trimmed');
  }

  void _clearSearch() {
    setState(() {
      _keyword = '';
      _controller.clear();
    });
  }

  void _switchType(SearchType t) {
    setState(() {
      _type = t;
      _keyword = '';
      _controller.clear();
      _selectedSourceIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _keyword.isEmpty ? _buildSearchHome() : _buildSearchResults(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      title: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F1F3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextField(
                controller: _controller,
                autofocus: _keyword.isEmpty,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: _hintText,
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                ),
                style: const TextStyle(
                  fontSize: AppFontSize.body,
                  color: AppColors.textPrimary,
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: _doSearch,
                onChanged: (v) => setState(() => _keyword = v),
              ),
            ),
            if (_keyword.isNotEmpty)
              GestureDetector(
                onTap: _clearSearch,
                child: const Icon(Icons.clear, color: AppColors.textSecondary, size: 18),
              ),
          ],
        ),
      ),
      actions: [
        if (_keyword.isNotEmpty)
          TextButton(
            onPressed: () => _doSearch(_keyword),
            child: const Text('搜索', style: TextStyle(color: AppColors.primary)),
          ),
        PopupMenuButton<SearchType>(
          icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
          onSelected: _switchType,
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: SearchType.video,
              child: Text('视频搜索'),
            ),
            const PopupMenuItem(
              value: SearchType.live,
              child: Text('直播搜索'),
            ),
            const PopupMenuItem(
              value: SearchType.tv,
              child: Text('电视搜索'),
            ),
            const PopupMenuItem(
              value: SearchType.video,
              enabled: false,
              child: Text('站源规则', style: TextStyle(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchHome() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _buildHotWords(),
        const SizedBox(height: AppSpacing.lg),
        _buildHistory(),
      ],
    );
  }

  Widget _buildHotWords() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _sectionTitle,
          style: const TextStyle(
            fontSize: AppFontSize.titleMedium,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: _hotWords.map((w) {
            return GestureDetector(
              onTap: () {
                _controller.text = w;
                _doSearch(w);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F1F3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  w,
                  style: const TextStyle(
                    fontSize: AppFontSize.caption,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildHistory() {
    if (_history.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '搜索历史',
              style: TextStyle(
                fontSize: AppFontSize.titleMedium,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _history.clear()),
              child: const Text(
                '清空',
                style: TextStyle(fontSize: AppFontSize.caption, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ..._history.map((h) => ListTile(
              dense: true,
              title: Text(h, style: const TextStyle(fontSize: AppFontSize.body)),
              trailing: GestureDetector(
                onTap: () => setState(() {
                  _history.remove(h);
                }),
                child: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
              ),
              onTap: () {
                _controller.text = h;
                _doSearch(h);
              },
            )),
      ],
    );
  }

  Widget _buildSearchResults() {
    switch (_type) {
      case SearchType.video:
        return _buildVideoResults();
      case SearchType.live:
        return _buildLiveResults();
      case SearchType.tv:
        return _buildTvResults();
    }
  }

  Widget _buildVideoResults() {
    final resultsAsync = ref.watch(searchProvider((_keyword, 1)));
    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, s) => _buildErrorView(e.toString(), () {
        ref.invalidate(searchProvider((_keyword, 1)));
      }),
      data: (sites) => _buildVideoResultsList(sites),
    );
  }

  Widget _buildLiveResults() {
    final resultsAsync = ref.watch(liveSearchProvider(_keyword));
    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, s) => _buildErrorView(e.toString(), () {
        ref.invalidate(liveSearchProvider(_keyword));
      }),
      data: (anchors) => _buildLiveResultsList(anchors),
    );
  }

  Widget _buildTvResults() {
    final resultsAsync = ref.watch(tvSearchProvider(_keyword));
    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, s) => _buildErrorView(e.toString(), () {
        ref.invalidate(tvSearchProvider(_keyword));
      }),
      data: (channels) => _buildTvResultsList(channels),
    );
  }

  Widget _buildErrorView(String msg, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.textSecondary, size: 48),
          const SizedBox(height: AppSpacing.md),
          Text(
            '搜索失败：$msg',
            style: const TextStyle(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoResultsList(List<SearchSiteResult> sites) {
    if (sites.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, color: AppColors.textSecondary, size: 48),
            SizedBox(height: AppSpacing.md),
            Text('没有找到相关影片', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    int totalCount = 0;
    for (final s in sites) totalCount += s.vods.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(
            '搜索完毕，共 ($totalCount) 条数据，来自 ${sites.length} 个站源',
            style: const TextStyle(fontSize: AppFontSize.caption, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left: Source list
              Container(
                width: 100,
                color: const Color(0xFFF8F8F8),
                child: ListView.builder(
                  itemCount: sites.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedSourceIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedSourceIndex = index;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : const Color(0xFFF8F8F8),
                          border: Border(
                            left: BorderSide(
                              color: isSelected ? AppColors.primary : Colors.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Text(
                          sites[index].sourceName,
                          style: TextStyle(
                            fontSize: AppFontSize.body,
                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Right: Results for selected source
              Expanded(
                child: _buildVodList(sites[_selectedSourceIndex].vods),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVodList(List<SearchVodItem> vods) {
    if (vods.isEmpty) {
      return const Center(
        child: Text('该站源暂无结果', style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.sm),
      itemCount: vods.length,
      itemBuilder: (context, index) {
        return _buildVodItem(vods[index]);
      },
    );
  }

  Widget _buildVodItem(SearchVodItem vod) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/player',
          arguments: {
            'sourceKey': vod.sourceKey,
            'vodId': vod.vodId,
            'title': vod.vodName,
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: vod.vodPic.isNotEmpty
                  ? Image.network(
                      vod.vodPic,
                      width: 80,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholder(),
                    )
                  : _buildPlaceholder(),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vod.vodName,
                    style: const TextStyle(
                      fontSize: AppFontSize.titleSmall,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '状态：${vod.vodRemarks.isEmpty ? '未知' : vod.vodRemarks}',
                    style: const TextStyle(fontSize: AppFontSize.caption, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '类型：${vod.typeName.isEmpty ? '未知' : vod.typeName}',
                    style: const TextStyle(fontSize: AppFontSize.caption, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'free',
                          style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          vod.sourceName,
                          style: const TextStyle(fontSize: AppFontSize.caption, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 100,
      color: AppColors.surface,
      child: const Icon(Icons.movie, color: AppColors.textSecondary, size: 32),
    );
  }

  Widget _buildLiveResultsList(List<AnchorModel> anchors) {
    if (anchors.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, color: AppColors.textSecondary, size: 48),
            SizedBox(height: AppSpacing.md),
            Text('没有找到相关主播', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.sm),
      itemCount: anchors.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.divider),
      itemBuilder: (_, i) {
        final a = anchors[i];
        return ListTile(
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.surface,
            child: a.avatar.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(a.avatar, fit: BoxFit.cover),
                  )
                : const Icon(Icons.person, color: AppColors.textSecondary, size: 28),
          ),
          title: Text(
            a.name,
            style: const TextStyle(
              fontSize: AppFontSize.body,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.category,
                style: const TextStyle(fontSize: AppFontSize.caption, color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '粉丝量:${a.viewers.toDouble()}',
                style: const TextStyle(fontSize: AppFontSize.caption, color: AppColors.textSecondary),
              ),
            ],
          ),
          onTap: () {
            LoggerUtil.d('Tap live anchor ${a.id} ${a.name}');
          },
        );
      },
    );
  }

  Widget _buildTvResultsList(List<ChannelModel> channels) {
    if (channels.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, color: AppColors.textSecondary, size: 48),
            SizedBox(height: AppSpacing.md),
            Text('电视台名称建议模糊搜索', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.sm),
      itemCount: channels.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.divider),
      itemBuilder: (_, i) {
        final c = channels[i];
        return ListTile(
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.surface,
            child: c.logo.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(c.logo, fit: BoxFit.cover),
                  )
                : Text(
                    c.name.isNotEmpty ? c.name[0] : '?',
                    style: const TextStyle(fontSize: AppFontSize.titleSmall, fontWeight: FontWeight.w600),
                  ),
          ),
          title: Text(
            c.name,
            style: const TextStyle(
              fontSize: AppFontSize.titleMedium,
              color: AppColors.textPrimary,
            ),
          ),
          onTap: () {
            LoggerUtil.d('Tap tv channel ${c.id} ${c.name}');
          },
        );
      },
    );
  }
}
