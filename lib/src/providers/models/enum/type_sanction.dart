import '../../../localization/l10n.dart';
enum TypeSanction {
  FINANCIAL,
  SUSPENSION,
  WARNING,
  EXCLUSION
}

extension TypeSanctionExtension on TypeSanction {
  String get displayName {
    switch (this) {
      case TypeSanction.FINANCIAL:
        return l10n.financialPenalty;
      case TypeSanction.SUSPENSION:
        return l10n.suspension;
      case TypeSanction.WARNING:
        return l10n.warning;
      case TypeSanction.EXCLUSION:
        return l10n.exclusion;
    }
  }
}
