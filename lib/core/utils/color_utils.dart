import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class ColorUtils {
  static Color fromHex(String hexColor) {
    try {
      final hex = hexColor.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }
}