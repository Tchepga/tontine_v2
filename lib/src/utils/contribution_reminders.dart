import '../localization/l10n.dart';
import '../providers/models/enum/loop_period.dart';
import '../providers/models/home_summary.dart';
import '../providers/models/tontine.dart';
import 'currency_utils.dart';
import 'home_summary_utils.dart';

/// Un rappel à afficher sur ce téléphone, à l'heure locale [at].
class ContributionReminder {
  final DateTime at;
  final String text;
  const ContributionReminder(this.at, this.text);
}

/// Nombre de périodes programmées d'avance. iOS garde 64 notifications au plus,
/// toutes tontines confondues.
const _periodsAhead = 4;
const _hour = 9;

/// Rappels du membre pour les prochains passages : un avant la date, un le
/// lendemain. Le téléphone ne sait pas ce qui est versé après la dernière
/// ouverture de l'application, d'où la formule prudente du second.
///
/// Sans ordre de passage daté, il n'y a pas de date à rappeler.
List<ContributionReminder> buildContributionReminders({
  required Tontine tontine,
  required int? memberId,
  required HomeSummary summary,
  required DateTime now,
}) {
  final config = tontine.config;
  final parts = config.parts ?? const <PartOrder>[];
  if (tontine.isClosed ||
      config.reminderMissingDepositsEnabled != true ||
      !parts.any((p) => p.memberId == memberId)) {
    return const [];
  }

  final loop = config.loopPeriod;
  final byPeriod = <DateTime, List<PartOrder>>{};
  for (final part in parts) {
    final date = part.period;
    if (date == null) continue;
    final start = periodStart(date, loop);
    if (start.isBefore(summary.periodStart)) continue;
    (byPeriod[start] ??= []).add(part);
  }

  final mine = summary.mine;
  final daysBefore = switch (loop) {
    LoopPeriod.DAILY => 0,
    LoopPeriod.WEEKLY => config.reminderDaysBefore.clamp(0, 6),
    LoopPeriod.MONTHLY => config.reminderDaysBefore,
  };

  final reminders = <ContributionReminder>[];
  final starts = byPeriod.keys.toList()..sort();
  for (final start in starts.take(_periodsAhead)) {
    final served = byPeriod[start]!;
    // Sa cotisation lui revient avec son pot.
    if (served.any((p) => p.memberId == memberId)) continue;
    final isCurrent = start == summary.periodStart;
    if (isCurrent &&
        mine?.status != ContributionStatus.toPay &&
        mine?.status != ContributionStatus.late) {
      continue;
    }

    final dates = served.map((p) => p.period!).toList()..sort();
    final due = dates.first;
    DateTime at(int days) =>
        DateTime(due.year, due.month, due.day + days, _hour);

    final contribution =
        isCurrent ? mine?.contribution.missing : mine?.contribution.expected;
    final fund = isCurrent ? mine?.fund.missing : mine?.fund.expected;
    final date = formatDayInText(due, now: now);
    final before = at(-daysBefore).isAfter(now) ? at(-daysBefore) : at(0);
    if (before.isAfter(now)) {
      reminders.add(ContributionReminder(
        before,
        contribution == null
            ? l10n.reminderDueOn(date)
            : l10n.reminderAmountDueOn(
                CurrencyUtils.formatAmountForCard(
                    contribution + (fund ?? 0), tontine.cashFlow.currency),
                date),
      ));
    }
    if (loop != LoopPeriod.DAILY && at(1).isAfter(now)) {
      reminders.add(ContributionReminder(at(1), l10n.reminderLate(date)));
    }
  }
  return reminders;
}
