import '../providers/models/deposit.dart';
import '../providers/models/enum/loop_period.dart';
import '../providers/models/enum/status_deposit.dart';
import '../providers/models/event.dart';
import '../providers/models/home_summary.dart';
import '../providers/models/member.dart';
import '../providers/models/tontine.dart';
import '../screen/services/tontine_service.dart';
import 'role_permissions.dart';

/// Nombre de périodes passées qui servent à déduire le montant d'une part.
const _historyPeriods = 3;

/// L'API garde le jour choisi par l'utilisateur, sans fuseau : on lit donc la
/// date telle qu'elle est écrite, sans la convertir.
DateTime _asWritten(DateTime d) =>
    DateTime(d.year, d.month, d.day, d.hour, d.minute);

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Premier jour de la période, décalée de [offset] périodes. Une semaine
/// commence le lundi.
DateTime periodStart(DateTime date, LoopPeriod period, {int offset = 0}) {
  switch (period) {
    case LoopPeriod.DAILY:
      return DateTime(date.year, date.month, date.day + offset);
    case LoopPeriod.WEEKLY:
      return DateTime(
          date.year, date.month, date.day - (date.weekday - 1) + 7 * offset);
    case LoopPeriod.MONTHLY:
      return DateTime(date.year, date.month + offset);
  }
}

enum _Kind { contribution, fund, other }

/// Seuls les versements du mois comptent : un remboursement, une sanction ou un
/// solde reporté n'est pas une cotisation.
_Kind _kindOf(Deposit deposit) {
  final reason = (deposit.reasons ?? '').trim().toLowerCase();
  if (reason.startsWith('fond')) return _Kind.fund;
  if (reason.isEmpty ||
      reason == 'versement' ||
      reason.startsWith('cotisation')) {
    return _Kind.contribution;
  }
  return _Kind.other;
}

/// Date la plus ancienne dont [buildHomeSummary] a besoin.
DateTime homeHistoryStart(Tontine tontine, DateTime now) => periodStart(
    now, tontine.config.loopPeriod,
    offset: -_historyPeriods);

/// Tous les versements depuis [from], page par page. L'API les trie du plus
/// récent au plus ancien, on s'arrête donc au premier plus ancien.
///
/// Lève une erreur plutôt que de rendre une liste incomplète.
Future<List<Deposit>> loadDepositsSince(
  TontineService service,
  int tontineId,
  DateTime from,
) async {
  const maxPages = 50;
  for (var attempt = 0; attempt < 3; attempt++) {
    final deposits = <int, Deposit>{};
    int? total;
    for (var page = 1; page <= maxPages; page++) {
      final result =
          await service.getDeposits(tontineId, page: page, limit: 100);
      total ??= result.total;
      // Un ajout ou une suppression entre deux pages décale la liste.
      if (result.total != total) break;
      for (final deposit in result.items) {
        deposits[deposit.id] = deposit;
      }
      final reachedStart = result.items.isNotEmpty &&
          _asWritten(result.items.last.creationDate).isBefore(from);
      if (reachedStart || !result.hasMore) {
        return deposits.values
            .where((d) => !_asWritten(d.creationDate).isBefore(from))
            .toList();
      }
    }
  }
  throw StateError('Liste des versements incomplète');
}

/// Calcule les données de l'accueil. [deposits] doit être complet depuis
/// [homeHistoryStart], voir [loadDepositsSince].
HomeSummary buildHomeSummary({
  required Tontine tontine,
  required int? memberId,
  required List<Deposit> deposits,
  required List<Event> events,
  required DateTime now,
}) {
  final loop = tontine.config.loopPeriod;
  final start = periodStart(now, loop);
  final end = periodStart(now, loop, offset: 1);

  final orders = (tontine.config.parts ?? const <PartOrder>[]).toList()
    ..sort((a, b) => a.order.compareTo(b.order));
  // Sans ordre de passage (enchères), chaque membre compte pour une part.
  int partsOf(int? id) =>
      orders.isEmpty ? 1 : orders.where((p) => p.memberId == id).length;
  final totalParts = orders.isEmpty ? tontine.members.length : orders.length;

  double sum(int? id, _Kind kind, DateTime from, DateTime to,
          StatusDeposit status) =>
      deposits.where((d) {
        final date = _asWritten(d.creationDate);
        return d.author?.id == id &&
            d.status == status &&
            _kindOf(d) == kind &&
            !date.isBefore(from) &&
            date.isBefore(to);
      }).fold(0.0, (total, d) => total + d.amount);

  /// L'API ne connaît pas le montant d'une part. On prend le montant validé par
  /// part le plus fréquent des périodes passées, sinon de la période en cours.
  /// Il faut deux paiements identiques et aucune égalité.
  double? amountPerPart(_Kind kind) {
    double? mostFrequent(Iterable<int> offsets) {
      final counts = <int, int>{};
      for (final offset in offsets) {
        final from = periodStart(now, loop, offset: offset);
        final to = periodStart(now, loop, offset: offset + 1);
        for (final member in tontine.members) {
          final parts = partsOf(member.id);
          if (parts == 0) continue;
          final paid = sum(member.id, kind, from, to, StatusDeposit.VALIDATED);
          if (paid <= 0) continue;
          final cents = (paid * 100 / parts).round();
          counts[cents] = (counts[cents] ?? 0) + 1;
        }
      }
      if (counts.isEmpty) return null;
      final sorted = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final tie = sorted.length > 1 && sorted[1].value == sorted[0].value;
      if (sorted.first.value < 2 || tie) return null;
      return sorted.first.key / 100;
    }

    return mostFrequent([for (var i = 1; i <= _historyPeriods; i++) -i]) ??
        mostFrequent([0]);
  }

  final contributionPerPart = amountPerPart(_Kind.contribution);
  final fundPerPart = amountPerPart(_Kind.fund);

  Payout? payoutBetween(DateTime from, DateTime to) {
    final served = orders.where((p) {
      final date = p.period;
      return date != null &&
          !_asWritten(date).isBefore(from) &&
          _asWritten(date).isBefore(to);
    }).toList();
    if (served.isEmpty) return null;
    final dates = served.map((p) => _day(p.period!)).toList()..sort();
    return Payout(
      parts: served,
      date: dates.first,
      pot: contributionPerPart == null
          ? null
          : contributionPerPart * totalParts,
    );
  }

  final current = tontine.isClosed ? null : payoutBetween(start, end);
  Payout? next;
  final later = orders
      .where((p) => p.period != null && !_asWritten(p.period!).isBefore(end))
      .map((p) => _day(p.period!))
      .toList()
    ..sort();
  if (later.isNotEmpty && !tontine.isClosed) {
    next = payoutBetween(periodStart(later.first, loop),
        periodStart(later.first, loop, offset: 1));
  }

  // Avec plusieurs passages dans la période, la première date fait foi.
  final dueDate = current?.date;
  final overdue = dueDate != null && _day(now).isAfter(dueDate);

  MemberPeriodStatus statusOf(Member member) {
    final parts = partsOf(member.id);
    PeriodAmount amount(_Kind kind, double? perPart) => PeriodAmount(
          expected: perPart == null ? null : perPart * parts,
          validated:
              sum(member.id, kind, start, end, StatusDeposit.VALIDATED),
          pending: sum(member.id, kind, start, end, StatusDeposit.PENDING),
        );
    final contribution = amount(_Kind.contribution, contributionPerPart);
    final expected = contribution.expected;

    final ContributionStatus status;
    if (parts == 0) {
      status = ContributionStatus.notConcerned;
    } else if (expected == null
        ? contribution.validated > 0 && contribution.pending == 0
        : contribution.validated >= expected - 0.005) {
      status = ContributionStatus.paid;
    } else if (expected == null
        ? contribution.pending > 0
        : contribution.missing == 0) {
      status = ContributionStatus.toValidate;
    } else {
      status = overdue ? ContributionStatus.late : ContributionStatus.toPay;
    }

    final dates = deposits
        .where((d) =>
            d.author?.id == member.id &&
            d.status != StatusDeposit.REJECTED &&
            _kindOf(d) == _Kind.contribution)
        .map((d) => _asWritten(d.creationDate))
        .where((d) => !d.isBefore(start) && d.isBefore(end))
        .toList()
      ..sort();

    return MemberPeriodStatus(
      member: member,
      parts: parts,
      status: status,
      contribution: contribution,
      fund: amount(_Kind.fund, fundPerPart),
      paidOn: dates.isEmpty ? null : dates.last,
    );
  }

  MemberPeriodStatus? mine;
  GroupStatus? group;
  if (!tontine.isClosed) {
    final all = tontine.members.map(statusOf).toList();
    mine = all.where((s) => s.member.id == memberId).firstOrNull;

    List<MemberPeriodStatus> having(Set<ContributionStatus> wanted) =>
        all.where((s) => wanted.contains(s.status)).toList();
    final toValidate = having({ContributionStatus.toValidate});
    final unpaid = having({ContributionStatus.toPay, ContributionStatus.late});
    final showNames =
        canManageTreasury(rolesForMemberInTontine(tontine, memberId));
    group = GroupStatus(
      paid: having({ContributionStatus.paid}).length,
      toValidate: toValidate.length,
      unpaid: unpaid.length,
      toValidateMembers: showNames ? toValidate : const [],
      unpaidMembers: showNames ? unpaid : const [],
    );
  }

  final nowAsWritten = _asWritten(now);
  final upcoming = events
      .where((e) =>
          !_asWritten(e.endDate ?? e.startDate).isBefore(nowAsWritten))
      .toList()
    ..sort((a, b) => a.startDate.compareTo(b.startDate));

  return HomeSummary(
    periodStart: start,
    periodEnd: end,
    dueDate: dueDate,
    mine: mine,
    group: group,
    current: current,
    next: next,
    nextEvent: upcoming.firstOrNull,
  );
}
