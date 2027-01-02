import '../../localization/l10n.dart';
import 'member.dart';

enum ReportReason {
  UNPAID,
  LATE,
  ABSENCE,
  RULES,
  OTHER,

  /// Créé par l'API avec une suspension ou une exclusion, jamais choisi.
  SANCTION;

  String get displayName => switch (this) {
        ReportReason.UNPAID => l10n.unpaidContribution,
        ReportReason.LATE => l10n.repeatedLateness,
        ReportReason.ABSENCE => l10n.repeatedAbsences,
        ReportReason.RULES => l10n.rulesNotFollowed,
        ReportReason.OTHER => l10n.other,
        ReportReason.SANCTION => l10n.penalty,
      };

  /// Comme dans l'API : assez grave pour avertir d'autres tontines.
  bool get isSerious => this == UNPAID || this == RULES || this == SANCTION;

  static ReportReason parse(Object? name) =>
      ReportReason.values.firstWhere((r) => r.name == name,
          orElse: () => ReportReason.OTHER);
}

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse('$value').toLocal();

/// Ce qu'un président voit avant d'ajouter un membre : ni motif, ni date.
class MemberWarning {
  final int reports;
  final bool excluded;
  final bool sanctioned;

  /// Trop de vérifications aujourd'hui : le profil n'a pas été vérifié.
  final bool limited;

  const MemberWarning(
      {this.reports = 0, this.excluded = false, this.sanctioned = false,
      this.limited = false});

  bool get isEmpty => reports == 0 && !excluded && !sanctioned && !limited;

  factory MemberWarning.fromJson(Map<String, dynamic> json) => MemberWarning(
        reports: json['reports'] ?? 0,
        excluded: json['excluded'] == true,
        sanctioned: json['sanctioned'] == true,
      );
}

/// Signalement qui vise la personne connectée.
class MyReport {
  final int id;
  final ReportReason reason;
  final String? description;
  final DateTime createdAt;
  final DateTime shareFrom;
  final DateTime shareUntil;
  final bool contested;
  final bool maintained;
  final bool appealed;
  final bool appealRejected;
  final String tontineTitle;

  MyReport({
    required this.id,
    required this.reason,
    this.description,
    required this.createdAt,
    required this.shareFrom,
    required this.shareUntil,
    this.contested = false,
    this.maintained = false,
    this.appealed = false,
    this.appealRejected = false,
    required this.tontineTitle,
  });

  factory MyReport.fromJson(Map<String, dynamic> json) => MyReport(
        id: json['id'],
        reason: ReportReason.parse(json['reason']),
        description: json['description'],
        createdAt: _date(json['createdAt'])!,
        shareFrom: _date(json['shareFrom'])!,
        shareUntil: _date(json['shareUntil'])!,
        contested: json['contestedAt'] != null,
        maintained: json['maintainedAt'] != null,
        appealed: json['appealedAt'] != null,
        appealRejected: json['appealRejectedAt'] != null,
        tontineTitle: json['tontineTitle'] ?? '',
      );
}

/// Signalement d'un membre, lu par le bureau.
class MemberReport {
  final int id;
  final ReportReason reason;
  final String? description;

  /// Vrai si le membre a été exclu en même temps.
  final bool excluded;
  final DateTime createdAt;
  final Member member;
  final Member author;

  /// Réponse du membre, s'il conteste.
  final String? contestation;
  final bool maintained;

  MemberReport({
    required this.id,
    required this.reason,
    this.description,
    this.excluded = false,
    required this.createdAt,
    required this.member,
    required this.author,
    this.contestation,
    this.maintained = false,
  });

  factory MemberReport.fromJson(Map<String, dynamic> json) => MemberReport(
        id: json['id'],
        reason: ReportReason.parse(json['reason']),
        description: json['description'],
        excluded: json['excluded'] == true,
        createdAt: _date(json['createdAt'])!,
        member: Member.fromJson(json['member']),
        author: Member.fromJson(json['author']),
        contestation: json['contestation'],
        maintained: json['maintainedAt'] != null,
      );
}
