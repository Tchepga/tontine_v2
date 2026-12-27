import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/type_notification.dart';
import 'package:tontine_v2/src/theme/app_theme.dart';

/// Contraste WCAG : 4,5 au minimum pour du texte.
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  final texts = {
    'primary': AppColors.primary,
    'primaryDark': AppColors.primaryDark,
    'secondary': AppColors.secondary,
    'secondaryDark': AppColors.secondaryDark,
    'tertiary': AppColors.tertiary,
    'tertiaryDark': AppColors.tertiaryDark,
    'error': AppColors.error,
    'success': AppColors.success,
    'warning': AppColors.warning,
    'info': AppColors.info,
    'textPrimary': AppColors.textPrimary,
    'textSecondary': AppColors.textSecondary,
    'textLight': AppColors.textLight,
    for (final role in Role.values) 'rôle $role': role.color,
    for (final type in TypeNotification.values)
      'notification $type': type.color,
  };

  texts.forEach((name, color) {
    test('$name se lit sur blanc, sur le fond et sur sa pastille', () {
      final badge = Color.alphaBlend(color.withAlpha(20), Colors.white);
      for (final back in [Colors.white, AppColors.background, badge]) {
        expect(contrast(color, back), greaterThanOrEqualTo(4.5));
      }
    });
  });
}
