import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ModernCardType {
  info,
  success,
  warning,
  error,
  primary,
  secondary,
}

class ModernCard extends StatelessWidget {
  final Widget child;
  final ModernCardType type;
  final IconData? icon;
  final String? title;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const ModernCard({
    super.key,
    required this.child,
    this.type = ModernCardType.info,
    this.icon,
    this.title,
    this.padding,
    this.margin,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColors = _getCardColors();

    Widget cardContent = Container(
      margin: margin ?? const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: cardColors.backgroundColor,
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null || icon != null) ...[
                  Row(
                    children: [
                      if (icon != null) ...[
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cardColors.iconBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            icon,
                            color: cardColors.iconColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (title != null)
                        Expanded(
                          child: Text(
                            title!,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: cardColors.textColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );

    return cardContent;
  }

  _CardColors _getCardColors() {
    switch (type) {
      case ModernCardType.info:
        return _CardColors(
          backgroundColor: _tint(AppColors.info, 10),
          iconBackgroundColor: AppColors.info.withAlpha(20),
          iconColor: AppColors.info,
          textColor: AppColors.textPrimary,
        );
      case ModernCardType.success:
        return _CardColors(
          backgroundColor: _tint(AppColors.success, 10),
          iconBackgroundColor: AppColors.success.withAlpha(20),
          iconColor: AppColors.success,
          textColor: AppColors.textPrimary,
        );
      case ModernCardType.warning:
        return _CardColors(
          backgroundColor: _tint(AppColors.warning, 10),
          iconBackgroundColor: AppColors.warning.withAlpha(20),
          iconColor: AppColors.warning,
          textColor: AppColors.textPrimary,
        );
      case ModernCardType.error:
        return _CardColors(
          backgroundColor: _tint(AppColors.error, 10),
          iconBackgroundColor: AppColors.error.withAlpha(20),
          iconColor: AppColors.error,
          textColor: AppColors.textPrimary,
        );
      case ModernCardType.primary:
        return _CardColors(
          backgroundColor: _tint(AppColors.primary, 10),
          iconBackgroundColor: AppColors.primary.withAlpha(20),
          iconColor: AppColors.primary,
          textColor: AppColors.textPrimary,
        );
      case ModernCardType.secondary:
        return _CardColors(
          backgroundColor: _tint(AppColors.secondary, 10),
          iconBackgroundColor: AppColors.secondary.withAlpha(20),
          iconColor: AppColors.secondary,
          textColor: AppColors.textPrimary,
        );
    }
  }
}

/// Teinte opaque : le contraste du texte ne dépend pas du fond derrière.
Color _tint(Color color, int alpha) =>
    Color.alphaBlend(color.withAlpha(alpha), Colors.white);

class _CardColors {
  final Color backgroundColor;
  final Color iconBackgroundColor;
  final Color iconColor;
  final Color textColor;

  _CardColors({
    required this.backgroundColor,
    required this.iconBackgroundColor,
    required this.iconColor,
    required this.textColor,
  });
}

// Widget helper pour créer des mini-cards de statistiques
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final ModernCardType type;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.type = ModernCardType.info,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      type: type,
      icon: icon,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
