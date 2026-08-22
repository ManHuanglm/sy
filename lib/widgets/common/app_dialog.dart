import 'package:flutter/material.dart';
import 'package:free_video/app/app_theme.dart';

/// 通用弹窗工具，统一 AlertDialog 样式
/// 避免页面到处写 showDialog（规范：工具类只做通用处理）
class AppDialog {
  AppDialog._();

  static Future<void> show(
    BuildContext context, {
    required String title,
    required Widget content,
    List<DialogAction>? actions,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title,
            style: const TextStyle(fontSize: AppFontSize.titleMedium)),
        content: SingleChildScrollView(child: content),
        actions: (actions ?? [DialogAction.primary('确定')])
            .map((a) => TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    a.onTap?.call();
                  },
                  child: Text(
                    a.text,
                    style: TextStyle(
                      color: a.primary
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class DialogAction {
  final String text;
  final bool primary;
  final VoidCallback? onTap;
  const DialogAction({
    required this.text,
    this.primary = false,
    this.onTap,
  });
  const DialogAction.primary(this.text, {this.onTap}) : primary = true;
  const DialogAction.cancel(this.text, {this.onTap}) : primary = false;
}
