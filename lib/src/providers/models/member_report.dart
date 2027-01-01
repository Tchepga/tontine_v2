import '../../localization/l10n.dart';
import 'member.dart';

enum ReportReason {
  UNPAID,
  LATE,
  ABSENCE,
  RULES,
  OTHER;

  String get displayName => switch (this) {
        ReportReason.UNPAID => l10n.unpaidContribution,
        ReportReason.LATE => l10n.repeatedLateness,
        ReportReason.ABSENCE => l10n.repeatedAbsences,
        ReportReason.RULES => l10n.rulesNotFollowed,
        ReportReason.OTHER => l10n.other,
      };
}

/// Signalement d'un membre, visible du bureau seulement.
class MemberReport {
  final int id;
  final ReportReason reason;
  final String? description;

  /// Vrai si le membre a été exclu en même temps.
  final bool excluded;
  final DateTime createdAt;
  final Member member;
  final Member author;

  MemberReport({
    required this.id,
    required this.reason,
    this.description,
    this.excluded = false,
    required this.createdAt,
    required this.member,
    required this.author,
  });

  factory MemberReport.fromJson(Map<String, dynamic> json) => MemberReport(
        id: json['id'],
        reason: ReportReason.values.firstWhere((r) => r.name == json['reason'],
            orElse: () => ReportReason.OTHER),
        description: json['description'],
        excluded: json['excluded'] == true,
        createdAt: DateTime.parse(json['createdAt']).toLocal(),
        member: Member.fromJson(json['member']),
        author: Member.fromJson(json['author']),
      );
}
