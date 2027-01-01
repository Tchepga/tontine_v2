import '../providers/models/deposit.dart';
import '../providers/models/pot_distribution.dart';
import '../providers/models/tontine.dart';
import 'home_summary_utils.dart';

/// Remise déjà notée pour ce passage. Un membre reçoit un seul pot par période,
/// même avec plusieurs parts.
PotDistribution? distributionOf(
    PartOrder part, Tontine tontine, List<PotDistribution> distributions) {
  final date = part.period;
  if (date == null) return null;
  final loop = tontine.config.loopPeriod;
  final start = periodStart(date, loop);
  return distributions
      .where((d) =>
          d.recipient.id == part.memberId &&
          periodStart(d.period, loop) == start)
      .firstOrNull;
}

/// Vrai dès le début de la période du passage.
bool canHandOver(PartOrder part, Tontine tontine, DateTime now) {
  final date = part.period;
  if (date == null) return false;
  final loop = tontine.config.loopPeriod;
  return !periodStart(date, loop).isAfter(periodStart(now, loop));
}

/// Montant proposé pour la remise.
class PotSuggestion {
  final double amount;

  /// Cotisation que le bénéficiaire n'a pas versée : elle n'est pas dans la
  /// caisse, elle est donc retirée de son pot.
  final double deducted;
  const PotSuggestion(this.amount, this.deducted);
}

/// `null` si le montant ne peut pas être déduit, ou si [deposits] ne remonte
/// pas jusqu'à la période du passage.
PotSuggestion? suggestPot(
  PartOrder part,
  Tontine tontine,
  List<Deposit>? deposits,
  DateTime now,
) {
  final date = part.period;
  if (date == null ||
      deposits == null ||
      periodStart(date, tontine.config.loopPeriod)
          .isBefore(homeHistoryStart(tontine, now))) {
    return null;
  }
  final summary = buildHomeSummary(
    tontine: tontine,
    memberId: part.memberId,
    deposits: deposits,
    events: const [],
    now: DateTime(date.year, date.month, date.day),
  );
  final current = summary.current;
  final pot = current?.pot;
  if (pot == null) return null;
  final served = current!.parts;
  final share = pot *
      served.where((p) => p.memberId == part.memberId).length /
      served.length;

  final own = summary.mine?.contribution;
  final missing = own?.expected == null
      ? 0.0
      : (own!.expected! - own.validated).clamp(0.0, share).toDouble();
  final amount = ((share - missing) * 100).round() / 100;
  return amount > 0 ? PotSuggestion(amount, missing) : null;
}
