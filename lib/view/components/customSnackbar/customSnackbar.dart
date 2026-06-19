import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';

import '../../utils/appcolors/appcolors.dart';


class CustomSnackbar {
  static void show({
    required String title,
    required String message,
    Color? backgroundColor,
    Color? textColor,
    Duration? duration,
    IconData? icon,
  }) {
    // Dismiss any active snackbars to prevent overlapping
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor ?? AppColor.primaryGradientColors[0].withOpacity(0.9),
      colorText: textColor ?? Colors.white,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.only(bottom: 25, left: 15, right: 15),
      borderRadius: 15,
      icon: icon != null ? Icon(icon, color: textColor ?? Colors.white) : null,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          blurRadius: 12,
          offset: const Offset(0, 4),
        )
      ],
      shouldIconPulse: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  static void showSuccess({
    required String title,
    required String message,
  }) {
    show(
      title: title,
      message: message,
      backgroundColor: Colors.green.shade600,
      textColor: Colors.white,
      icon: Icons.check_circle_outline,
    );
  }

  static void showError({
    required String title,
    required String message,
  }) {
    show(
      title: title,
      message: message,
      backgroundColor: Colors.redAccent,
      textColor: Colors.white,
      icon: Icons.error_outline,
    );
  }

  static void showWarning({
    required String title,
    required String message,
  }) {
    show(
      title: title,
      message: message,
      backgroundColor: Colors.orangeAccent,
      textColor: Colors.white,
      icon: Icons.warning_amber_outlined,
    );
  }
}
