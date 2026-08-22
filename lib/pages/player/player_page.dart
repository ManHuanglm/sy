import 'dart:async';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/models/vod_detail_model.dart';
import 'package:free_video/providers/source_provider.dart';
import 'package:free_video/providers/vod_cms_provider.dart';
import 'package:free_video/widgets/common/app_dialog.dart';
import 'package:video_player/video_player.dart';

class PlayerPageArgs {
  final String sourceKey;
  final String vodId;
  final String? fallbackTitle;
  const PlayerPageArgs({
    required this.sourceKey,
    required this.vodId,
    this.fallbackTitle,
  });

  static PlayerPageArgs? fromSettings(RouteSettings s) {
    final args = s.arguments;
    if (args is PlayerPageArgs) return args;
    if (args is Map) {
      final m = Map<String, dynamic>.from(args as Map);
      return PlayerPageArgs(
        sourceKey: (m['sourceKey'] as String?) ?? 'hongniu',
        vodId: (m['vodId'] as String?) ?? '',
        fallbackTitle: m['title'] as String?,
      );
    }
    return null;
  }
}

class PlayerPage extends ConsumerStatefulWidget {
  final PlayerPageArgs? args;
  const PlayerPage({super.key, this.args});

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> {
  late PlayerPageArgs _args;
  int _lineIndex = 0;
  int _episodeIndex = 0;
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _playerLoading = true;
  String? _playerError;

  static const List<_FallbackSource> _fallbacks = [
    _FallbackSource(
      '样例一',
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    ),
    _FallbackSource(
      '样例二',
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    ),
  ];
  int _fallbackIndex = 0;

  @override
  void initState() {
    super.initState();
    _args = widget.args ?? const PlayerPageArgs(sourceKey: 'hongniu', vodId: '');
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<_PlayResolveResult> _resolvePlayable(CmsVodDetail detail) async {
    final lines = detail.getPlayLines();
    if (lines.isEmpty) {
      return _PlayResolveResult(url: _fallbacks[_fallbackIndex].url, resolved: true, source: 'demo fallback');
    }
    _lineIndex = _lineIndex.clamp(0, lines.length - 1);
    final eps = lines[_lineIndex].episodes;
    if (eps.isEmpty) {
      return _PlayResolveResult(url: _fallbacks[_fallbackIndex].url, resolved: true, source: 'demo fallback');
    }
    _episodeIndex = _episodeIndex.clamp(0, eps.length - 1);
    final ep = eps[_episodeIndex];
    LoggerUtil.d('Play episode line=${lines[_lineIndex].name} ep=${ep.name} url=${ep.url}');
    if (_isDirectLink(ep.url)) {
      return _PlayResolveResult(url: ep.url, resolved: true, source: 'direct ${lines[_lineIndex].name}');
    }
    try {
      final repo = ref.read(vodCmsRepositoryProvider);
      final r = await repo.resolvePlayUrl(ep.url);
      LoggerUtil.d('Parse result message=${r.message} url=${r.playableUrl}');
      if (r.resolved && r.playableUrl.isNotEmpty) {
        return _PlayResolveResult(url: r.playableUrl, resolved: true, source: r.message);
      }
      if (r.playableUrl.isNotEmpty) {
        return _PlayResolveResult(url: r.playableUrl, resolved: false, source: r.message);
      }
    } catch (e, s) {
      LoggerUtil.e('解析失败', e, s);
    }
    return _PlayResolveResult(url: ep.url, resolved: false, source: 'unresolved ep url');
  }

  bool _isDirectLink(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final path = uri.path.toLowerCase();
    if (path.endsWith('.m3u8') ||
        path.endsWith('.mp4') ||
        path.endsWith('.flv') ||
        path.endsWith('.webm') ||
        path.endsWith('.mkv') ||
        path.endsWith('.mov')) {
      return true;
    }
    final lower = url.toLowerCase();
    return lower.contains('mp4?') || lower.contains('.m3u8?');
  }

  static String? _validatePlayableUrl(String url) {
    final u = Uri.tryParse(url);
    if (u == null) return 'URL 无法解析';
    if (u.scheme != 'http' && u.scheme != 'https') return '仅支持 http/https 协议';
    if (!u.hasAuthority || u.host.isEmpty) return 'URL 缺少 host';
    return null;
  }

  static String _describeInitError(Object e) {
    final msg = e.toString();
    final runtime = e.runtimeType.toString();
    if (msg.contains('timeout') ||
        runtime.contains('Timeout') ||
        msg.contains('timed out')) {
      return '播放器连接超时（>15s），源可能较慢或被屏蔽';
    }
    if (msg.contains('403') || runtime.contains('403')) {
      return '服务器返回 403，直链可能已过期或需要 Referer/Cookie';
    }
    if (msg.contains('404')) {
      return '服务器返回 404，播放文件不存在';
    }
    if (msg.contains('handshake') || msg.contains('certificate') || msg.contains('CERTIFICATE')) {
      return 'HTTPS 证书握手失败，可尝试切换线路';
    }
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      return '网络无法连接：DNS 解析失败或被墙';
    }
    if (msg.contains('format') || msg.contains('codec') || msg.contains('not supported')) {
      return '播放格式不被系统播放器支持';
    }
    return '播放失败($runtime)，已自动尝试切换线路';
  }

  Future<void> _startPlay(CmsVodDetail detail) async {
    // P2 跨站源 fallback：收集可用站源 key（当前源 + 其他 searchable 源）
    final sourceKeys = <String>[_args.sourceKey];
    try {
      final sites = await ref.read(sourceRepositoryProvider).getSearchableSites();
      for (final s in sites) {
        if (s.key != _args.sourceKey && !sourceKeys.contains(s.key)) {
          sourceKeys.add(s.key);
        }
      }
    } catch (_) {}

    String lastError = '';
    int sourceIndex = 0;

    while (sourceIndex < sourceKeys.length) {
      final sourceKey = sourceKeys[sourceIndex];
      final currentDetail = sourceKey == _args.sourceKey
          ? detail
          : await _tryFetchDetail(sourceKey, _args.vodId);

      if (currentDetail == null || !_hasPlayableLines(currentDetail)) {
        sourceIndex++;
        _lineIndex = 0;
        _episodeIndex = 0;
        continue;
      }

      final lines = currentDetail.getPlayLines();
      final totalLines = lines.isEmpty ? 1 : lines.length;
      final tried = <int>{};

      while (tried.length < totalLines) {
        final tryLine = lines.isEmpty ? 0 : _lineIndex;
        if (!tried.add(tryLine)) break;

        if (mounted) {
          setState(() {
            _playerLoading = true;
            _playerError = null;
          });
        }
        _chewieController?.dispose();
        await _videoController?.dispose();
        _chewieController = null;
        _videoController = null;

        final result = await _resolvePlayable(currentDetail);
        LoggerUtil.d('Playable [src=$sourceKey]: resolved=${result.resolved} source=${result.source} url=${result.url}');

        final invalid = _validatePlayableUrl(result.url);
        if (invalid != null) {
          lastError = '直链非法：$invalid';
          final next = _advanceLine(lines);
          if (next != null && mounted) {
            setState(() {
              _lineIndex = next;
              _episodeIndex = 0;
            });
          } else {
            break;
          }
          continue;
        }

        final controller = VideoPlayerController.networkUrl(Uri.parse(result.url));
        try {
          await controller.initialize().timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw TimeoutException('controller init timeout'),
          );
          final chewie = ChewieController(
            videoPlayerController: controller,
            autoPlay: true,
            looping: false,
            allowFullScreen: true,
            showOptions: false,
            materialProgressColors: ChewieProgressColors(
              playedColor: AppColors.primary,
              handleColor: AppColors.primary,
              bufferedColor: const Color(0x55FFFFFF),
              backgroundColor: const Color(0x33000000),
            ),
          );
          if (mounted) {
            setState(() {
              _videoController = controller;
              _chewieController = chewie;
              _playerLoading = false;
            });
          } else {
            chewie.dispose();
            await controller.dispose();
          }
          return;
        } catch (e, s) {
          LoggerUtil.e('视频初始化失败 src=$sourceKey line=$_lineIndex', e, s);
          await controller.dispose();
          lastError = _describeInitError(e);
          final next = _advanceLine(lines);
          if (next != null) {
            if (mounted) {
              setState(() {
                _lineIndex = next;
                _episodeIndex = 0;
              });
            }
            continue;
          }
        }
      }

      // 当前源所有线路失败 → 切换到下一个站源
      sourceIndex++;
      _lineIndex = 0;
      _episodeIndex = 0;

      if (sourceIndex < sourceKeys.length && mounted) {
        LoggerUtil.d('Cross-source fallback: trying ${sourceKeys[sourceIndex]}');
      }
    }

    if (mounted) {
      setState(() {
        _playerLoading = false;
        _playerError = lastError.isNotEmpty
            ? '$lastError；已尝试全部线路和站源'
            : '所有线路和站源均失败';
      });
    }
  }

  Future<CmsVodDetail?> _tryFetchDetail(String sourceKey, String vodId) async {
    try {
      final repo = ref.read(vodCmsRepositoryProvider);
      return await repo.getVodDetail(sourceKey, vodId)
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      LoggerUtil.d('Cross-source detail failed $sourceKey: $e');
      return null;
    }
  }

  bool _hasPlayableLines(CmsVodDetail d) {
    final lines = d.getPlayLines();
    if (lines.isEmpty) return false;
    return lines.any((l) => l.episodes.isNotEmpty);
  }

  int? _advanceLine(List<VodPlayLine> lines) {
    if (lines.isEmpty) return null;
    if (lines.length <= 1) return null;
    final next = (_lineIndex + 1) % lines.length;
    if (next == 0 && _lineIndex == lines.length - 1) return null;
    return next;
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(vodDetailProvider((_args.sourceKey, _args.vodId)));
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(_args.fallbackTitle ?? '播放详情'),
        leading: const BackButton(color: Colors.white),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: detailAsync.when(
        loading: () => const _PlayerLoadingView(message: '正在拉取影片信息…'),
        error: (e, s) => _DetailErrorView(
          error: e.toString(),
          onRetry: () {
            ref.invalidate(vodDetailProvider((_args.sourceKey, _args.vodId)));
          },
          onPlayFallback: () {
            _startPlay(const CmsVodDetail()).then((_) {});
          },
        ),
        data: (detail) => _buildBody(detail),
      ),
    );
  }

  Widget _buildBody(CmsVodDetail detail) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chewieController == null && _playerLoading) {
        _startPlay(detail);
      }
    });
    final lines = detail.getPlayLines();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildPlayer(),
        _buildInfoBar(detail),
        _buildActionButtons(),
        if (lines.isNotEmpty) ...[
          _SectionTitle(
              title: '播放线路 (${lines.length})  ${_currentLineName(lines)}'),
          _buildLineChips(lines, detail),
        ],
        _SectionTitle(
            title:
                '播放列表 ${_episodeCount(lines)} 集，当前第 ${_episodeIndex + 1} 集'),
        _buildEpisodeGrid(lines, detail),
      ],
    );
  }

  Widget _buildPlayer() {
    if (_playerLoading) {
      return const SizedBox(
        height: 220,
        child: ColoredBox(
          color: Colors.black,
          child: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }
    if (_playerError != null) {
      return SizedBox(
        height: 220,
        child: ColoredBox(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline,
                    color: Colors.white54, size: 40),
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Text(_playerError!,
                      style: const TextStyle(color: Colors.white54),
                      textAlign: TextAlign.center),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: _showParseMenu,
                  child: const Text('切换解析源/样例'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Chewie(controller: _chewieController!),
    );
  }

  Widget _buildInfoBar(CmsVodDetail detail) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.md),
      color: const Color(0xFF222222),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.vodName.isEmpty
                ? (_args.fallbackTitle ?? '播放详情')
                : detail.vodName,
            style: const TextStyle(
                color: Colors.white,
                fontSize: AppFontSize.titleMedium,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _meta(detail),
            style: const TextStyle(color: Colors.white60, fontSize: AppFontSize.caption),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (detail.vodRemarks.isNotEmpty)
            Text(
              '状态：${detail.vodRemarks}',
              style: const TextStyle(color: AppColors.primary, fontSize: AppFontSize.caption),
            ),
          if (detail.vodContent.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              detail.vodContent.replaceAll(RegExp(r'<[^>]+>'), ''),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: AppFontSize.body),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _showOperateDialog,
              child: const Text('操作说明'),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: OutlinedButton(
              onPressed: _showParseMenu,
              child: const Text('切换解析源'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChips(List<VodPlayLine> lines, CmsVodDetail detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: List.generate(lines.length, (i) {
          final active = i == _lineIndex;
          return ChoiceChip(
            label: Text('${lines[i].name} (${lines[i].episodes.length})'),
            selected: active,
            onSelected: (_) {
              if (i == _lineIndex) return;
              setState(() {
                _lineIndex = i;
                _episodeIndex = 0;
                _playerLoading = true;
                _chewieController?.dispose();
                _videoController?.dispose();
                _chewieController = null;
                _videoController = null;
              });
              _startPlay(detail);
            },
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(
              color: active ? Colors.white : AppColors.textPrimary,
              fontSize: AppFontSize.caption,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEpisodeGrid(List<VodPlayLine> lines, CmsVodDetail detail) {
    final eps = lines.isEmpty ? const <VodEpisode>[] : lines[_lineIndex].episodes;
    if (eps.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Text('没有可播放的剧集', style: TextStyle(color: Colors.white70)),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: eps.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: 2.2,
        ),
        itemBuilder: (_, i) {
          final active = i == _episodeIndex;
          return OutlinedButton(
            onPressed: () {
              if (i == _episodeIndex && _chewieController != null) return;
              setState(() {
                _episodeIndex = i;
                _playerLoading = true;
                _chewieController?.dispose();
                _videoController?.dispose();
                _chewieController = null;
                _videoController = null;
              });
              _startPlay(detail);
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: active ? AppColors.primary : AppColors.divider,
                width: active ? 1.4 : 1,
              ),
              backgroundColor:
                  active ? AppColors.primary.withOpacity(0.08) : null,
            ),
            child: Text(eps[i].name,
                style: TextStyle(
                  fontSize: AppFontSize.caption,
                  color: active ? AppColors.primary : AppColors.textPrimary,
                )),
          );
        },
      ),
    );
  }

  String _currentLineName(List<VodPlayLine> lines) {
    if (lines.isEmpty) return '';
    _lineIndex = _lineIndex.clamp(0, lines.length - 1);
    return '- 当前：${lines[_lineIndex].name}';
  }

  int _episodeCount(List<VodPlayLine> lines) {
    if (lines.isEmpty) return 0;
    _lineIndex = _lineIndex.clamp(0, lines.length - 1);
    return lines[_lineIndex].episodes.length;
  }

  String _meta(CmsVodDetail d) {
    final parts = <String>[];
    if (d.typeName.isNotEmpty) parts.add(d.typeName);
    if (d.vodYear.isNotEmpty) parts.add(d.vodYear);
    if (d.vodArea.isNotEmpty) parts.add(d.vodArea);
    if (d.vodLang.isNotEmpty) parts.add(d.vodLang);
    if (d.vodDirector.isNotEmpty) parts.add('导演 ${d.vodDirector}');
    if (d.vodActor.isNotEmpty) parts.add('主演 ${d.vodActor.split(',').take(3).join(',')}');
    return parts.join(' / ');
  }

  void _showOperateDialog() {
    AppDialog.show(
      context,
      title: '操作说明',
      content: const Text(
        '1. 优先使用 CMS 采集接口获取详情（?ac=detail），解析 vod_play_from 拆成多条播放线路。\n\n'
        '2. 选中某集：若 URL 是 .m3u8/.mp4 直链则直接播放；否则走 parse 源拼接得到直链。\n\n'
        '3. 失败时自动跨站源 fallback，或点击"切换解析源/样例"手动切换。',
        style: TextStyle(fontSize: AppFontSize.caption, height: 1.7),
      ),
    );
  }

  void _showParseMenu() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Text('解析接口 / 样例',
                  style: TextStyle(fontSize: AppFontSize.titleMedium)),
            ),
            const Divider(height: 1),
            for (int i = 0; i < _fallbacks.length; i++)
              ListTile(
                title: Text('演示样例 ${i + 1}：${_fallbacks[i].name}'),
                trailing: i == _fallbackIndex
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _fallbackIndex = i;
                    _playerLoading = true;
                    _chewieController?.dispose();
                    _videoController?.dispose();
                    _chewieController = null;
                    _videoController = null;
                  });
                  ref
                      .read(vodDetailProvider((_args.sourceKey, _args.vodId)).future)
                      .then((detail) => _startPlay(detail))
                      .catchError((_) => _startPlay(const CmsVodDetail()));
                },
              ),
            ListTile(
              title: const Text('重新使用 parse 源解析当前集'),
              leading: const Icon(Icons.refresh),
              onTap: () {
                Navigator.pop(context);
                ref
                    .read(vodDetailProvider((_args.sourceKey, _args.vodId)).future)
                    .then((detail) {
                  setState(() {
                    _playerLoading = true;
                    _playerError = null;
                  });
                  _startPlay(detail);
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: AppFontSize.body,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _FallbackSource {
  final String name;
  final String url;
  const _FallbackSource(this.name, this.url);
}

class _PlayResolveResult {
  final String url;
  final bool resolved;
  final String source;
  const _PlayResolveResult({
    required this.url,
    required this.resolved,
    required this.source,
  });
}

class _PlayerLoadingView extends StatelessWidget {
  final String message;
  const _PlayerLoadingView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Colors.white),
          const SizedBox(height: AppSpacing.md),
          Text(message, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _DetailErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final VoidCallback onPlayFallback;
  const _DetailErrorView({
    required this.error,
    required this.onRetry,
    required this.onPlayFallback,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, color: Colors.white54, size: 48),
          const SizedBox(height: AppSpacing.md),
          Text('获取影片信息失败：$error',
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                    onPressed: onRetry, child: const Text('重试')),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ElevatedButton(
                    onPressed: onPlayFallback, child: const Text('播放样例')),
              ),
            ],
          )
        ],
      ),
    );
  }
}
