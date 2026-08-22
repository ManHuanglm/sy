import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:free_video/app/app_theme.dart';

/// Toast 统一封装，避免页面到处写 Fluttertoast.showToast
class ToastUtil {
  ToastUtil._();

  static void show(String msg, {ToastType type = ToastType.info}) {
    final bg = switch (type) {
      ToastType.info => AppColors.textPrimary,
      ToastType.success => const Color(0xFF52C41A),
      ToastType.warning => const Color(0xFFFFA500),
      ToastType.error => AppColors.primary,
    };
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      backgroundColor: bg,
      textColor: Colors.white,
      fontSize: 14,
    );
  }

  static void success(String msg) => show(msg, type: ToastType.success);
  static void warning(String msg) => show(msg, type: ToastType.warning);
  static void error(String msg) => show(msg, type: ToastType.error);
}

enum ToastType { info, success, warning, error }
