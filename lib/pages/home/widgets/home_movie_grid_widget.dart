import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/models/movie_model.dart';
import 'package:free_video/providers/vod_cms_provider.dart';

/// 首页电影网格：通过 homeMoviesProvider 获取 CMS 采集数据（支持分页）
/// Widget 不直接调用 Dio，全部走 Provider→Repository（规范第五条）
class HomeMovieGridWidget extends ConsumerStatefulWidget {
  final HomeTabArg tabArg;
  const HomeMovieGridWidget({super.key, required this.tabArg});

  @override
  ConsumerState<HomeMovieGridWidget> createState() =>
      _HomeMovieGridWidgetState();
}

class _HomeMovieGridWidgetState extends ConsumerState<HomeMovieGridWidget> {
  static const double _kLoadMoreThreshold = 120;
  bool _loadingMore = false;

  @override
  Widget build(BuildContext context) {
    final arg = widget.tabArg;
    final moviesAsync = ref.watch(homeMoviesProvider(arg));

    return NotificationListener<ScrollNotification>(
      onNotification: (notif) {
        if (notif is ScrollUpdateNotification) {
          final metrics = notif.metrics;
          if (metrics.maxScrollExtent - metrics.pixels <
              _kLoadMoreThreshold) {
            _triggerLoadMore(arg);
          }
        }
        return false;
      },
      child: moviesAsync.when(
        loading: () => const _Loading(),
        error: (e, _) => _Error(msg: '$e'),
        data: (movies) => movies.isEmpty
            ? const _EmptyState()
            : _MovieGrid(
                movies: movies,
                loadingMore: _loadingMore,
                hasMore: _hasMore(arg),
              ),
      ),
    );
  }

  bool _hasMore(HomeTabArg arg) {
    final notifier = ref.read(homeMoviesProvider(arg).notifier);
    return notifier.hasMore;
  }

  Future<void> _triggerLoadMore(HomeTabArg arg) async {
    if (_loadingMore) return;
    final notifier = ref.read(homeMoviesProvider(arg).notifier);
    if (!notifier.hasMore) return;
    setState(() => _loadingMore = true);
    try {
      await notifier.loadMore();
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xxl),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _Error extends StatelessWidget {
  final String msg;
  const _Error({required this.msg});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Center(child: Text('加载失败：$msg')),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xxl),
      child: Center(
        child: Text('暂无数据', style: TextStyle(color: AppColors.textSecondary)),
      ),
    );
  }
}

class _MovieGrid extends StatelessWidget {
  final List<MovieModel> movies;
  final bool loadingMore;
  final bool hasMore;
  const _MovieGrid({
    required this.movies,
    required this.loadingMore,
    required this.hasMore,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount = movies.length + 1;
    return GridView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.52,
      ),
      itemBuilder: (_, i) {
        if (i == movies.length) {
          return _buildFooter();
        }
        return _MovieCard(movie: movies[i]);
      },
    );
  }

  Widget _buildFooter() {
    if (loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        )),
      );
    }
    if (!hasMore && movies.length >= 20) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: Text('—— 已加载全部 ——',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _MovieCard extends StatelessWidget {
  final MovieModel movie;
  const _MovieCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (movie.vodId.isNotEmpty) {
          Navigator.pushNamed(
            context,
            '/player',
            arguments: {
              'sourceKey': movie.sourceKey,
              'vodId': movie.vodId,
              'title': movie.title,
            },
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(6),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildCover()),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: AppFontSize.caption),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCover() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (movie.cover.isNotEmpty)
          Image.network(
            movie.cover,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          )
        else
          _buildPlaceholder(),
        if (movie.vodRemarks.isNotEmpty)
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                movie.vodRemarks,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFCCCCCC),
      child: const Center(
        child: Icon(Icons.movie, color: Colors.white54, size: 32),
      ),
    );
  }
}
