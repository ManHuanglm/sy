import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';
import 'package:free_video/core/constants/app_constants.dart';
import 'package:free_video/core/utils/toast_util.dart';
import 'package:free_video/widgets/common/app_dialog.dart';

/// 设置页：版本检测/反馈/关于/免责声明/播放器选择
/// 弹窗统一走 AppDialog 工具，页面只负责 UI 展示与监听回调
class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置'), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        children: [
          ListTile(
            title: const Text('当前版本'),
            subtitle: const Text('Free v${AppConstants.appVersion}'),
            trailing: const Text('点击检测更新'),
            onTap: () => _checkVersion(context),
          ),
          const Divider(color: AppColors.divider, height: 1),
          ListTile(
            title: const Text('意见反馈'),
            subtitle: const Text('有什么想法可以告诉我'),
            onTap: () => _showFeedback(context),
          ),
          const Divider(color: AppColors.divider, height: 1),
          ListTile(
            title: const Text('关于软件'),
            subtitle: const Text('开源协议'),
            onTap: () => _showAbout(context),
          ),
          const Divider(color: AppColors.divider, height: 1),
          ListTile(
            title: const Text('免责声明'),
            onTap: () => _showDisclaimer(context),
          ),
          const Divider(color: AppColors.divider, height: 1),
          ListTile(
            title: const Text('视频设置'),
            subtitle: const Text('首选播放器'),
            onTap: () => _showPlayerSelect(context),
          ),
        ],
      ),
    );
  }

  /// 版本检测：模拟 loading → 已是最新
  Future<void> _checkVersion(BuildContext context) async {
    ToastUtil.show('正在检测...');
    await Future.delayed(const Duration(seconds: 1));
    if (!context.mounted) return;
    AppDialog.show(
      context,
      title: '版本检测',
      content: const Text('当前已是最新版本：v${AppConstants.appVersion}'),
    );
  }

  void _showFeedback(BuildContext context) {
    AppDialog.show(
      context,
      title: '意见反馈',
      content: const TextField(
        maxLines: 4,
        decoration: InputDecoration(
          hintText: '请输入您的意见或建议...',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        const DialogAction.cancel('取消'),
        DialogAction.primary('提交', onTap: () => ToastUtil.success('已提交，感谢反馈')),
      ],
    );
  }

  void _showAbout(BuildContext context) {
    AppDialog.show(
      context,
      title: '关于软件',
      content: const Text(
        '闪映 v${AppConstants.appVersion}\n'
        '基于 Flutter 开发\n'
        '开源协议：MIT',
      ),
    );
  }

  void _showDisclaimer(BuildContext context) {
    AppDialog.show(
      context,
      title: '免责声明',
      content: const Text(
        '本 APP 搜索到的任何资源均来自各网站提供的公开引用资源，'
        '本 APP 不存储、制作、上传、下载任何内容。'
        '任何单位或个人通过本 APP 链接到的第三方内容若无意侵犯到您的权益，'
        '请联系作者，收到邮件后会尽快屏蔽相关链接及内容。',
        style: TextStyle(fontSize: AppFontSize.caption, height: 1.7),
      ),
    );
  }

  void _showPlayerSelect(BuildContext context) {
    AppDialog.show(
      context,
      title: '首选播放器',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          ListTile(
            leading: Icon(Icons.check_circle, color: AppColors.primary),
            title: Text('ExoPlayer'),
            subtitle: Text('支持弹幕、倍速、自动下一集'),
          ),
          ListTile(
            leading: Icon(Icons.radio_button_unchecked,
                color: AppColors.textSecondary),
            title: Text('WebPlayer'),
            subtitle: Text('兼容性好、解析快'),
          ),
        ],
      ),
    );
  }
}
