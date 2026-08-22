import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 主题页（占位）
class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('主题'), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          ListTile(title: Text('默认白'), trailing: Text('使用中')),
          Divider(color: AppColors.divider),
          ListTile(title: Text('酷安绿'), trailing: Text('使用')),
          Divider(color: AppColors.divider),
          ListTile(title: Text('姨妈红'), trailing: Text('使用')),
          Divider(color: AppColors.divider),
          ListTile(title: Text('哔哩粉'), trailing: Text('使用')),
        ],
      ),
    );
  }
}
