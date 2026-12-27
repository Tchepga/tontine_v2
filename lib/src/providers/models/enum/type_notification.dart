import '../../../theme/app_theme.dart';
import 'package:flutter/material.dart';

enum TypeNotification {
  DEPOSIT,
  MEMBER,
  SANCTION,
  RAPPORT,
  LOAN,
  EVENT,
  REMINDER,
  OTHER;

  String get displayName {
    switch (this) {
      case TypeNotification.DEPOSIT:
        return 'Dépôt';
      case TypeNotification.MEMBER:
        return 'Membre';
      case TypeNotification.SANCTION:
        return 'Sanction';
      case TypeNotification.RAPPORT:
        return 'Rapport';
      case TypeNotification.LOAN:
        return 'Prêt';
      case TypeNotification.EVENT:
        return 'Événement';
      case TypeNotification.REMINDER:
        return 'Rappel';
      case TypeNotification.OTHER:
        return 'Autre';
    }
  }

  Color get color {
    switch (this) {
      case TypeNotification.DEPOSIT:
        return AppColors.success;
      case TypeNotification.MEMBER:
        return AppColors.info;
      case TypeNotification.SANCTION:
        return AppColors.error;
      case TypeNotification.RAPPORT:
        return Colors.purple;
      case TypeNotification.LOAN:
        return AppColors.warning;
      case TypeNotification.EVENT:
        return const Color(0xFF00695C);
      case TypeNotification.REMINDER:
        return AppColors.warning;
      case TypeNotification.OTHER:
        return AppColors.textSecondary;
    }
  }
} 