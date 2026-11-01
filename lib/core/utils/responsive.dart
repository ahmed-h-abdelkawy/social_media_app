import 'package:flutter/widgets.dart';

enum WindowSize { compact, medium, expanded }

abstract final class Breakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  /// أقصى عرض لمحتوى الـ feed والصفحات العادية
  static const double contentMaxWidth = 600;

  /// أقصى عرض للفورمات (Login / Register)
  static const double formMaxWidth = 440;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  WindowSize get windowSize {
    final width = screenWidth;
    if (width >= Breakpoints.expanded) return WindowSize.expanded;
    if (width >= Breakpoints.medium) return WindowSize.medium;
    return WindowSize.compact;
  }

  bool get isCompact => windowSize == WindowSize.compact;

  /// مسافة جانبية حسب حجم الشاشة
  double get pagePadding => switch (windowSize) {
    WindowSize.compact => 20,
    WindowSize.medium => 32,
    WindowSize.expanded => 40,
  };
}
