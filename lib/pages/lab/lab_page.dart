import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 实验室页（占位）
class LabPage extends StatelessWidget {
  const LabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('实验室'), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          ListTile(title: Text('运动刷步'), subtitle: Text('支持支付宝蚂蚁森林、微信运动')),
          Divider(color: AppColors.divider),
          ListTile(title: Text('开发者调试'), subtitle: Text('提示错误信息')),
        ],
      ),
    );
  }
}
