import 'event.dart';
import 'member.dart';
import 'tontine.dart';

enum ContributionStatus {
  /// Tout le montant attendu est validé.
  paid,

  /// Bénéficiaire de la période qui n'a pas tout versé : sa cotisation lui
  /// revient avec son pot, il ne doit donc rien.
  included,

  /// Le montant est versé, mais le bureau doit encore en valider une partie.
  toValidate,

  /// Il manque de l'argent, la date n'est pas passée.
  toPay,

  /// Il manque de l'argent et la date est passée.
  late,

  /// Ce membre n'a pas de part dans la tontine.
  notConcerned,
}

/// Ce qu'un membre a versé pour la période, comparé à ce qui est attendu.
class PeriodAmount {
  /// `null` quand le montant attendu ne peut pas être déduit.
  final double? expected;
  final double validated;
  final double pending;

  const PeriodAmount({
    required this.expected,
    required this.validated,
    required this.pending,
  });

  /// Reste à verser, sans compter ce qui attend une validation.
  double? get missing {
    final expected = this.expected;
    if (expected == null) return null;
    final rest = expected - validated - pending;
    return rest < 0.005 ? 0 : rest;
  }
}

class MemberPeriodStatus {
  final Member member;
  final int parts;
  final ContributionStatus status;
  final PeriodAmount contribution;

  /// Le fond est suivi à part : il ne change pas [status].
  final PeriodAmount fund;

  /// Date du dernier versement de cotisation non rejeté de la période.
  final DateTime? paidOn;

  const MemberPeriodStatus({
    required this.member,
    required this.parts,
    required this.status,
    required this.contribution,
    required this.fund,
    required this.paidOn,
  });
}

class GroupStatus {
  /// Membres à jour, bénéficiaire compris.
  final int paid;
  final int toValidate;
  final int unpaid;

  /// Noms réservés au bureau (gestion de la trésorerie) ; vides sinon.
  final List<MemberPeriodStatus> toValidateMembers;
  final List<MemberPeriodStatus> unpaidMembers;

  const GroupStatus({
    required this.paid,
    required this.toValidate,
    required this.unpaid,
    this.toValidateMembers = const [],
    this.unpaidMembers = const [],
  });

  int get total => paid + toValidate + unpaid;
}

class Payout {
  /// Plusieurs parts peuvent être servies à la même période.
  final List<PartOrder> parts;
  final DateTime date;

  /// Cotisations attendues pour toute la période, sans le fond, à partager
  /// entre les parts servies. `null` si le montant ne peut pas être déduit.
  final double? pot;

  const Payout({required this.parts, required this.date, required this.pot});
}

/// Données de l'accueil, pour la période en cours.
class HomeSummary {
  final DateTime periodStart;

  /// Premier jour de la période suivante.
  final DateTime periodEnd;

  /// Date de passage de la période. `null` si elle n'est pas définie : rien
  /// n'est alors déclaré en retard.
  final DateTime? dueDate;

  /// `null` si la tontine est clôturée ou si le membre n'en fait pas partie.
  final MemberPeriodStatus? mine;

  /// `null` si la tontine est clôturée.
  final GroupStatus? group;
  final Payout? current;
  final Payout? next;
  final Event? nextEvent;

  const HomeSummary({
    required this.periodStart,
    required this.periodEnd,
    required this.dueDate,
    required this.mine,
    required this.group,
    required this.current,
    required this.next,
    required this.nextEvent,
  });
}
