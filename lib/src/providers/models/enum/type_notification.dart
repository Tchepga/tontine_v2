import '../../../localization/l10n.dart';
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
        return l10n.deposit;
      case TypeNotification.MEMBER:
        return l10n.member2;
      case TypeNotification.SANCTION:
        return l10n.penalty;
      case TypeNotification.RAPPORT:
        return l10n.report;
      case TypeNotification.LOAN:
        return l10n.loan;
      case TypeNotification.EVENT:
        return l10n.event;
      case TypeNotification.REMINDER:
        return l10n.reminder;
      case TypeNotification.OTHER:
        return l10n.other;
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