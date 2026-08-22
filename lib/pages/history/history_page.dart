import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 播放记录页（占位）
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('播放记录'),
        leading: const BackButton(),
        actions: const [Text('删除'), SizedBox(width: AppSpacing.md)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          _HistoryItem(
              title: '镖人：风起大漠', source: '观看至：爱奇艺', time: '08月21日 12:48:31'),
          SizedBox(height: AppSpacing.md),
          _HistoryItem(
              title: '战狼2', source: '观看至：腾讯视频 58%', time: '08月21日 11:17:48'),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final String title;
  final String source;
  final String time;
  const _HistoryItem({
    required this.title,
    required this.source,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFFCCCCCC),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.xs),
              Text(source, style: const TextStyle(fontSize: AppFontSize.body)),
              const SizedBox(height: AppSpacing.xs),
              Text(time, style: const TextStyle(fontSize: AppFontSize.body)),
            ],
          ),
        ),
      ],
    );
  }
}
