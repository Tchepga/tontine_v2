import '../localization/l10n.dart';
import '../providers/models/deposit.dart';
import '../providers/models/enum/status_deposit.dart';

/// Ex. « Décembre 2026 ».
String monthLabel(DateTime date) => '${monthNames[date.month - 1]} ${date.year}';

/// Mouvements d'un même mois, dans l'ordre reçu de l'API.
class DepositMonth {
  final DateTime month;
  final List<Deposit> deposits = [];

  /// Somme des mouvements validés. `null` si toutes les lignes du mois ne sont
  /// pas encore chargées, ou si les devises sont mélangées.
  double? total;

  DepositMonth(this.month);
}

bool _sameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

/// Regroupe [loaded] par mois en gardant les lignes voulues par [keep].
/// [complete] indique qu'il ne reste aucune page à charger : sinon, le mois le
/// plus ancien peut être incomplet. [amountOf] : montant à compter, si ce n'est
/// pas celui du mouvement.
List<DepositMonth> groupByMonth(
  List<Deposit> loaded, {
  required bool complete,
  bool Function(Deposit deposit)? keep,
  double Function(Deposit deposit)? amountOf,
}) {
  final months = <DepositMonth>[];
  for (final deposit in loaded) {
    if (keep != null && !keep(deposit)) continue;
    if (months.isEmpty ||
        !_sameMonth(months.last.month, deposit.creationDate)) {
      months.add(DepositMonth(deposit.creationDate));
    }
    months.last.deposits.add(deposit);
  }
  for (final month in months) {
    final partial =
        !complete && _sameMonth(month.month, loaded.last.creationDate);
    final currencies = month.deposits.map((d) => d.currency).toSet();
    if (partial || currencies.length > 1) continue;
    month.total = month.deposits
        .where((d) => d.status == StatusDeposit.VALIDATED)
        .fold<double>(0, (sum, d) => sum + (amountOf?.call(d) ?? d.amount));
  }
  return months;
}
