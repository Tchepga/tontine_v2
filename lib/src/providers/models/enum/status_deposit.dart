import '../../../localization/l10n.dart';
enum StatusDeposit { 
  PENDING, 
  VALIDATED, 
  REJECTED 
  }

StatusDeposit statusDepositFromString(String status) {
  return StatusDeposit.values.firstWhere((e) => e.toString().split('.').last == status);
}

String statusDepositToString(StatusDeposit status) {
  return status.toString().split('.').last;
}

extension StatusDepositExtension on StatusDeposit {
  String get displayName {
    switch (this) {
      case StatusDeposit.PENDING:
        return l10n.pending;
      case StatusDeposit.VALIDATED:
        return l10n.approved;
      case StatusDeposit.REJECTED:
        return l10n.rejected;
      }
  }
}
