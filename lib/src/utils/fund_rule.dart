import '../providers/models/deposit.dart';
import '../providers/models/tontine.dart';
import '../localization/l10n.dart';
import '../providers/models/enum/currency.dart';
import 'currency_utils.dart';
import 'deposit_kind.dart';

/// Ce qu'une part verse pour une période.
class ShareAmounts {
  /// Part de cotisation, qui va au pot. `null` si elle n'est pas réglée.
  final double? contribution;
  final double fund;

  const ShareAmounts({required this.contribution, required this.fund});

  double? get total => contribution == null ? null : contribution! + fund;
}

/// Seul endroit qui dit si le fonds s'ajoute à la cotisation réglée
/// (100 + 10 = 110 versés, pot de 100 par part) ou s'il y est compris
/// (100 versés, pot de 90 par part). L'API retient le même fonds dans les deux
/// cas.
const fundIsAddedToContribution = true;

/// `null` tant que rien n'est réglé : l'application déduit alors les montants
/// des périodes passées.
ShareAmounts? shareAmountsOf(ConfigTontine config) {
  final contribution = config.contributionPerShare;
  final fund =
      config.fundEnabled == true ? (config.fundPerShare ?? 0.0) : 0.0;
  if (contribution == null && fund == 0) return null;
  return ShareAmounts(
    contribution: contribution == null || fundIsAddedToContribution
        ? contribution
        : contribution - fund,
    fund: fund,
  );
}

/// Ce qui va au fonds : la part retenue par l'API, ou tout un ancien
/// versement « Fond ».
double fundPartOf(Deposit deposit) =>
    depositKindOf(deposit) == DepositKind.fund
        ? deposit.amount
        : deposit.fundAmount;

/// Montant d'un mouvement une fois le fonds retiré.
double amountWithoutFund(Deposit deposit) =>
    deposit.amount - fundPartOf(deposit);

/// Ex. « 100 € de cotisation + 10 € de fonds ».
String contributionAndFund(
        double contribution, double fund, Currency currency) =>
    l10n.contributionAndFund(
      CurrencyUtils.formatAmountForCard(contribution, currency),
      CurrencyUtils.formatAmountForCard(fund, currency),
    );
