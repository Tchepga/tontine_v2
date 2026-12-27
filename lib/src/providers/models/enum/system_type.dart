import '../../../localization/l10n.dart';
enum SystemType {
  PART,
  AUCTION,
}

extension SystemTypeExtension on SystemType {
  String get displayName {
    switch (this) {
      case SystemType.PART:
        return l10n.shareSystem;
      case SystemType.AUCTION:
        return l10n.auctionSystem;
    }
  }

  String get description {
    switch (this) {
      case SystemType.PART:
        return l10n.membersReceiveTheirShareInASet;
      case SystemType.AUCTION:
        return l10n.membersBidToGetTheAvailableFunds;
    }
  }

  String get value {
    switch (this) {
      case SystemType.PART:
        return 'PART';
      case SystemType.AUCTION:
        return 'AUCTION';
    }
  }
}

SystemType systemTypeFromString(String value) {
  switch (value.toUpperCase()) {
    case 'PART':
      return SystemType.PART;
    case 'AUCTION':
      return SystemType.AUCTION;
    default:
      return SystemType.PART; // Valeur par défaut
  }
}
