import 'dart:async';

import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 首页 Banner 自动轮播：PageView + Timer(3s) + 指示器联动
/// 页面销毁必须取消 Timer 与 PageController（规范第四条第三点）
class HomeBannerWidget extends StatefulWidget {
  const HomeBannerWidget({super.key});

  @override
  State<HomeBannerWidget> createState() => _HomeBannerWidgetState();
}

class _HomeBannerWidgetState extends State<HomeBannerWidget> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _current = 0;

  static const Duration _autoDuration = Duration(seconds: 3);
  static const Duration _animDuration = Duration(milliseconds: 350);

  /// 3 张 Banner 数据（标题 + 渐变色）
  static const List<_BannerData> _banners = [
    _BannerData('重温经典 畅玩无限\nNES/FC 模拟器', 0xFF333333, 0xFFE64962),
    _BannerData('聚合全网影视\n免费追剧不发愁', 0xFF1677FF, 0xFF52C41A),
    _BannerData('电视直播 随时随地\n央视卫视 一键直达', 0xFF722ED1, 0xFFE64962),
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(_autoDuration, (_) => _nextPage());
  }

  void _nextPage() {
    if (!mounted) return;
    final next = (_current + 1) % _banners.length;
    _controller.animateToPage(next,
        duration: _animDuration, curve: Curves.easeInOut);
  }

  void _onPageChanged(int i) {
    if (mounted) setState(() => _current = i);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 180,
          child: Stack(
            children: [
              _buildPageView(),
              _buildDots(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageView() {
    return PageView.builder(
      controller: _controller,
      itemCount: _banners.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (_, i) => _BannerItem(data: _banners[i]),
    );
  }

  Widget _buildDots() {
    return Positioned(
      bottom: 10,
      right: 14,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children:
            List.generate(_banners.length, (i) => _Dot(active: i == _current)),
      ),
    );
  }
}

class _BannerItem extends StatelessWidget {
  final _BannerData data;
  const _BannerItem({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(data.colorStart), Color(data.colorEnd)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Text(
        data.title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: AppFontSize.titleMedium,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool active;
  const _Dot({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2.5),
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: active ? Colors.white : const Color(0x80FFFFFF),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _BannerData {
  final String title;
  final int colorStart;
  final int colorEnd;
  const _BannerData(this.title, this.colorStart, this.colorEnd);
}
