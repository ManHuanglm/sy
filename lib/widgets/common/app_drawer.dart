import 'package:flutter/material.dart';
import 'package:free_video/app/app_routes.dart';
import 'package:free_video/app/app_theme.dart';

/// 侧边抽屉：观看记录 / 音乐下载 / 我的主题 / 即刻分享 / 软件设置
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // 抽屉头部（用户区）
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.bgPage),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Color(0xFFDDDDDD),
                  child: Icon(Icons.person, color: Colors.white, size: 40),
                ),
                SizedBox(height: AppSpacing.sm),
                Text('登录 / 注册',
                    style: TextStyle(fontSize: AppFontSize.titleMedium)),
              ],
            ),
          ),
          ..._menuItems.map((item) {
            return ListTile(
              leading: Icon(item.icon, color: AppColors.textSecondary),
              title: Text(item.title),
              onTap: () {
                Navigator.pop(context); // 关闭抽屉
                if (item.route != null) {
                  Navigator.pushNamed(context, item.route!);
                }
              },
            );
          }),
        ],
      ),
    );
  }
}

class _DrawerMenuItem {
  final IconData icon;
  final String title;
  final String? route;
  const _DrawerMenuItem(this.icon, this.title, this.route);
}

final List<_DrawerMenuItem> _menuItems = [
  _DrawerMenuItem(Icons.history, '观看记录', AppRoutes.history),
  _DrawerMenuItem(Icons.music_note, '音乐下载', null),
  _DrawerMenuItem(Icons.palette, '我的主题', AppRoutes.theme),
  _DrawerMenuItem(Icons.share, '即刻分享', null),
  _DrawerMenuItem(Icons.settings, '软件设置', AppRoutes.setting),
];
