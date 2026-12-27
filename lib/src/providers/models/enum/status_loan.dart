import '../../../localization/l10n.dart';
enum StatusLoan {
  PENDING,
  PAID,
  CANCELLED,
  REJECTED,
  APPROVED,
}

StatusLoan fromStringToStatusLoan(String status) {
  return StatusLoan.values.firstWhere((s) => s.toString().split('.').last == status.toUpperCase());
}

extension StatusLoanExtension on StatusLoan {
  String get displayName {
    switch (this) {
      case StatusLoan.PENDING:
        return l10n.pending;
      case StatusLoan.PAID:
        return l10n.paid;
      case StatusLoan.CANCELLED:
        return l10n.cancelled;
      case StatusLoan.REJECTED:
        return l10n.rejected;
      case StatusLoan.APPROVED:
        return l10n.approved2;
    }
  }
}
