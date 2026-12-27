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
        return 'Président';
      case Role.VICE_PRESIDENT:
        return 'Vice-président';
      case Role.ACCOUNT_MANAGER:
        return 'Trésorier';
      case Role.OFFICE_MANAGER:
        return 'Gestionnaire';
      case Role.SECRETARY:
        return 'Secrétaire';
      case Role.TONTINARD:
        return 'Membre';
    }
  }

  String get description {
    switch (this) {
      case Role.PRESIDENT:
        return 'Tous les droits - Gestion complète';
      case Role.VICE_PRESIDENT:
        return 'Droits étendus (hors actions réservées au président)';
      case Role.ACCOUNT_MANAGER:
        return 'Gestion de la trésorerie';
      case Role.OFFICE_MANAGER:
        return kLoansEnabled
            ? 'Validation des prêts'
            : 'Gestion du bureau et des sanctions';
      case Role.SECRETARY:
        return 'Gestion des rapports';
      case Role.TONTINARD:
        return kLoansEnabled
            ? 'Consultation et demande de prêts'
            : 'Consultation';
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
        return AppColors.primary.withValues(alpha: 0.75);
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
