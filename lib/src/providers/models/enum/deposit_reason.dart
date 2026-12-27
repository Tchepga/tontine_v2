import '../../../localization/l10n.dart';
enum DepositReason {
  VERSEMENT,
  REMBOURSEMENT,
  SANCTION,
  AUTRE
}

DepositReason depositReasonFromString(String reason) {
  final normalized = reason.trim().toUpperCase();
  if (normalized.isEmpty) {
    return DepositReason.VERSEMENT;
  }
  return DepositReason.values.firstWhere(
    (e) => e.toString().split('.').last == normalized,
    orElse: () => DepositReason.AUTRE,
  );
}

String depositReasonToString(DepositReason reason) {
  return reason.toString().split('.').last;
}

extension DepositReasonExtension on DepositReason {
  String get displayName {
    switch (this) {
      case DepositReason.VERSEMENT:
        return l10n.contribution;
      case DepositReason.REMBOURSEMENT:
        return l10n.repayment;
      case DepositReason.SANCTION:
        return l10n.penalty;
      case DepositReason.AUTRE:
        return l10n.other;
    }
  }
} 