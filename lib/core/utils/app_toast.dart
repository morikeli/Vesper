import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

class AppToast {
  AppToast._();

  static void success(
    BuildContext context, {
    required String message,
    String? description,
  }) {
    _show(
      context,
      message: message,
      description: description,
      type: ToastificationType.success,
    );
  }

  static void warning(
    BuildContext context, {
    required String message,
    String? description,
  }) {
    _show(
      context,
      message: message,
      description: description,
      type: ToastificationType.warning,
    );
  }

  static void error(
    BuildContext context, {
    required String message,
    String? description,
  }) {
    _show(
      context,
      message: message,
      description: description,
      type: ToastificationType.error,
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    String? description,
    required ToastificationType type,
  }) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.fillColored,
      title: Text(message),
      description: description != null ? Text(description) : null,
      alignment: Alignment.bottomRight,
      autoCloseDuration: const Duration(seconds: 4),
      animationDuration: const Duration(milliseconds: 300),
      showProgressBar: true,
      closeButton: const ToastCloseButton(),
    );
  }
}
