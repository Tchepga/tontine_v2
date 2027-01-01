import '../../../providers/models/member_report.dart';

class MemberReportDto {
  final ReportReason reason;
  final String description;

  const MemberReportDto({required this.reason, this.description = ''});

  Map<String, dynamic> toJson() => {
        'reason': reason.name,
        if (description.trim().isNotEmpty) 'description': description.trim(),
      };
}
