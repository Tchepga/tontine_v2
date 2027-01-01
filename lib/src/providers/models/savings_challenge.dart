import 'enum/currency.dart';
import 'member.dart';

enum SavingsRhythm { WEEKLY, MONTHLY }

/// Membre qui participe au défi, et les étapes qu'il a cochées.
class SavingsParticipant {
  final Member member;
  final Set<int> steps;

  const SavingsParticipant({required this.member, required this.steps});

  factory SavingsParticipant.fromJson(Map<String, dynamic> json) =>
      SavingsParticipant(
        member: Member.fromJson(json['member']),
        steps: {for (final step in json['steps'] as List) step as int},
      );
}

/// Défi d'épargne du groupe. Du suivi seul : chacun garde son argent, rien
/// n'entre dans le solde de la tontine.
class SavingsChallenge {
  final int id;
  final String title;
  final double firstAmount;
  final double increment;
  final int stepCount;
  final SavingsRhythm rhythm;

  /// Jour sans heure.
  final DateTime startDate;
  final Currency currency;
  final DateTime? stoppedAt;
  final List<SavingsParticipant> participants;

  const SavingsChallenge({
    required this.id,
    required this.title,
    required this.firstAmount,
    required this.increment,
    required this.stepCount,
    required this.rhythm,
    required this.startDate,
    required this.currency,
    this.stoppedAt,
    this.participants = const [],
  });

  factory SavingsChallenge.fromJson(Map<String, dynamic> json) =>
      SavingsChallenge(
        id: json['id'],
        title: json['title'],
        firstAmount: (json['firstAmount'] as num).toDouble(),
        increment: (json['increment'] as num).toDouble(),
        stepCount: json['stepCount'],
        rhythm: SavingsRhythm.values.byName(json['rhythm']),
        startDate: DateTime.parse(json['startDate']),
        currency: currencyFromString(json['currency']),
        stoppedAt: json['stoppedAt'] == null
            ? null
            : DateTime.parse(json['stoppedAt']).toLocal(),
        participants: [
          for (final p in json['participants'] as List)
            SavingsParticipant.fromJson(p),
        ],
      );

  /// Calculé en centimes : pas d'erreur d'arrondi dans les totaux.
  int _cents(int step) =>
      (firstAmount * 100).round() + (step - 1) * (increment * 100).round();

  double amountOf(int step) => _cents(step) / 100;

  double get goal => savedFor([for (var i = 1; i <= stepCount; i++) i]);

  double savedFor(Iterable<int> steps) =>
      steps.fold(0, (sum, step) => sum + _cents(step)) / 100;

  /// Premier jour d'une étape. Même calcul dans l'API : en mensuel, un départ
  /// le 31 tombe le dernier jour des mois plus courts.
  DateTime stepStart(int step) {
    final DateTime(:year, :month, :day) = startDate;
    if (rhythm == SavingsRhythm.WEEKLY) {
      return DateTime(year, month, day + 7 * (step - 1));
    }
    final lastDay = DateTime(year, month + step, 0).day;
    return DateTime(year, month + step - 1, day < lastDay ? day : lastDay);
  }

  /// Étapes déjà commencées, de 0 (pas encore) à [stepCount].
  int startedSteps(DateTime now) {
    var count = 0;
    while (count < stepCount && !stepStart(count + 1).isAfter(now)) {
      count++;
    }
    return count;
  }

  bool isOver(DateTime now) =>
      stoppedAt != null || !stepStart(stepCount + 1).isAfter(now);

  SavingsParticipant? participant(int? memberId) => memberId == null
      ? null
      : participants.where((p) => p.member.id == memberId).firstOrNull;
}
