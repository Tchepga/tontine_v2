import '../../../localization/l10n.dart';
import 'package:flutter/material.dart';
import '../../../config/feature_flags.dart';
import '../../../theme/app_theme.dart';

enum Role {
  PRESIDENT,
  VICE_PRESIDENT,
  ACCOUNT_MANAGER,
  OFFICE_MANAGER,
  TONTINARD,
  SECRETARY,
}

Role fromStringToRole(String role) {
  final normalized = role.trim().toUpperCase();
  return Role.values.firstWhere(
    (r) => r.name == normalized,
    orElse: () => Role.TONTINARD,
  );
}

Role parseRole(dynamic role) {
  if (role is List && role.isNotEmpty) {
    return parseRole(role.first);
  }
  if (role is String) {
    return fromStringToRole(role);
  }
  throw ArgumentError('Invalid role value: $role');
}

extension RoleExtension on Role {
  String get displayName {
    switch (this) {
      case Role.PRESIDENT:
        return l10n.president;
      case Role.VICE_PRESIDENT:
        return l10n.vicePresident;
      case Role.ACCOUNT_MANAGER:
        return l10n.treasurer;
      case Role.OFFICE_MANAGER:
        return l10n.manager;
      case Role.SECRETARY:
        return l10n.secretary;
      case Role.TONTINARD:
        return l10n.member2;
    }
  }

  String get description {
    switch (this) {
      case Role.PRESIDENT:
        return l10n.allRightsFullManagement;
      case Role.VICE_PRESIDENT:
        return l10n.extendedRightsExceptActionsReservedForThe;
      case Role.ACCOUNT_MANAGER:
        return l10n.treasuryManagement;
      case Role.OFFICE_MANAGER:
        return kLoansEnabled
            ? l10n.loanApproval
            : l10n.committeeAndPenaltyManagement;
      case Role.SECRETARY:
        return l10n.reportManagement;
      case Role.TONTINARD:
        return kLoansEnabled
            ? l10n.viewAndRequestLoans
            : l10n.viewOnly;
    }
  }

  IconData get icon {
    switch (this) {
      case Role.PRESIDENT:
        return Icons.stars;
      case Role.VICE_PRESIDENT:
        return Icons.star_half;
      case Role.ACCOUNT_MANAGER:
        return Icons.account_balance;
      case Role.OFFICE_MANAGER:
        return Icons.business_center;
      case Role.SECRETARY:
        return Icons.description;
      case Role.TONTINARD:
        return Icons.person;
    }
  }

  Color get color {
    switch (this) {
      case Role.PRESIDENT:
        return AppColors.primary;
      case Role.VICE_PRESIDENT:
        return AppColors.primaryDark;
      case Role.ACCOUNT_MANAGER:
        return AppColors.success;
      case Role.OFFICE_MANAGER:
        return AppColors.secondary;
      case Role.SECRETARY:
        return AppColors.tertiary;
      case Role.TONTINARD:
        return AppColors.textSecondary;
    }
  }
}
