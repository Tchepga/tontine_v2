import '../localization/l10n.dart';
import '../providers/models/deposit.dart';

/// Nature d'un mouvement, lue dans son motif : l'API n'a pas de champ dédié.
enum DepositKind { contribution, penalty, fund, repayment, other }

/// Le motif est un code (VERSEMENT) ou un texte libre (« Cotisation Mai »).
DepositKind depositKindOf(Deposit deposit) {
  final reason = (deposit.reasons ?? '').trim().toLowerCase();
  if (reason.startsWith('fond')) return DepositKind.fund;
  if (reason.startsWith('sanction')) return DepositKind.penalty;
  if (reason.startsWith('remboursement')) return DepositKind.repayment;
  if (reason.isEmpty ||
      reason == 'versement' ||
      reason.startsWith('cotisation')) {
    return DepositKind.contribution;
  }
  return DepositKind.other;
}

extension DepositKindLabel on DepositKind {
  String get label => switch (this) {
        DepositKind.contribution => l10n.contribution,
        DepositKind.penalty => l10n.penalty,
        DepositKind.fund => l10n.fund,
        DepositKind.repayment => l10n.repayment,
        DepositKind.other => l10n.other,
      };
}
