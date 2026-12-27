import '../../../localization/l10n.dart';
enum DepositType {
  COTISATION,
  FOND,
}

/// L'API n'envoie pas de type : comme elle, on reconnaît un fond à son motif.
DepositType depositTypeFromString(String? type, {String? reasons}) {
  if (type == null || type.isEmpty) {
    return (reasons ?? '').toLowerCase().startsWith('fond')
        ? DepositType.FOND
        : DepositType.COTISATION;
  }
  return DepositType.values.firstWhere(
    (e) => e.toString().split('.').last == type.trim().toUpperCase(),
    orElse: () => DepositType.COTISATION,
  );
}

extension DepositTypeExtension on DepositType {
  String get displayName {
    switch (this) {
      case DepositType.COTISATION:
        return l10n.contribution;
      case DepositType.FOND:
        return l10n.fund;
    }
  }
}
