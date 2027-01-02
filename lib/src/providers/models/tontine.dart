import 'enum/loop_period.dart';
import 'enum/type_mouvement.dart';
import 'enum/system_type.dart';
import 'enum/currency.dart';
import 'enum/tontine_status.dart';
import 'member.dart';
import 'opening_history.dart';
import 'cashflow.dart';
import 'event.dart';
import 'rapport_meeting.dart';
import 'sanction.dart';

class RateMap {
  final int id;
  final double minAmount;
  final double maxAmount;
  final double rate;

  RateMap({
    required this.id,
    required this.minAmount,
    required this.maxAmount,
    required this.rate,
  });

  factory RateMap.fromJson(Map<String, dynamic> json) {
    return RateMap(
      id: json['id'],
      minAmount: (json['minAmount'] as num).toDouble(),
      maxAmount: (json['maxAmount'] as num).toDouble(),
      rate: (json['rate'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'minAmount': minAmount,
      'maxAmount': maxAmount,
      'rate': rate,
    };
  }
}

class PartOrder {
  final int id;
  final int order;
  final Member member;
  final DateTime? period;

  PartOrder({
    required this.id,
    required this.order,
    required this.member,
    this.period,
  });

  /// ID membre résolu depuis l'objet nested ou la FK `memberId`.
  int? get memberId => member.id;

  factory PartOrder.fromJson(Map<String, dynamic> json) {
    Member member;
    if (json['member'] is Map) {
      member = Member.fromJson(Map<String, dynamic>.from(json['member'] as Map));
    } else {
      final rawId = json['memberId'] ??
          json['member_id'] ??
          (json['member'] is num ? json['member'] : null);
      final parsedId = rawId is int
          ? rawId
          : rawId is num
              ? rawId.toInt()
              : int.tryParse(rawId?.toString() ?? '');
      member = Member(
        id: parsedId,
        email: '',
        firstname: null,
        lastname: null,
        phone: null,
        avatar: null,
        country: null,
        user: null,
      );
    }

    DateTime? period;
    final rawPeriod = json['period'];
    if (rawPeriod is String) {
      period = DateTime.tryParse(rawPeriod);
    } else if (rawPeriod is DateTime) {
      period = rawPeriod;
    }

    return PartOrder(
      id: json['id'] ?? 0,
      order: json['order'] ?? 0,
      member: member,
      period: period,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order': order,
      'member': member.toJson(),
      'memberId': member.id,
      'period': period?.toIso8601String(),
    };
  }
}

class ConfigTontine {
  final int id;
  final double defaultLoanRate;
  final int? defaultLoanDuration;
  final LoopPeriod loopPeriod;
  final List<RateMap> rateMaps;
  final double minLoanAmount;
  final int countPersonPerMovement;
  final MovementType movementType;
  final int countMaxMember;
  final SystemType systemType;
  final List<PartOrder>? parts;

  /// Rappels de cotisation programmés sur le téléphone de chaque membre.
  /// `null` : cette version de l'API ne connaît pas ce réglage.
  final bool? reminderMissingDepositsEnabled;
  final int reminderDaysBefore;

  /// Enregistrement des remises du pot. `null` : inconnu de l'API.
  final bool? potDistributionEnabled;

  /// Défis d'épargne du groupe. `null` : inconnu de l'API.
  final bool? savingsChallengeEnabled;

  /// Cotisation d'une part pour une période.
  final double? contributionPerShare;

  /// `null` : cette version de l'API ne connaît pas ce réglage.
  final bool? fundEnabled;
  final double? fundPerShare;

  ConfigTontine({
    required this.id,
    this.defaultLoanRate = 0,
    this.defaultLoanDuration,
    this.loopPeriod = LoopPeriod.MONTHLY,
    this.minLoanAmount = 0,
    this.countPersonPerMovement = 1,
    this.movementType = MovementType.ROTATIVE,
    this.countMaxMember = 12,
    this.systemType = SystemType.PART,
    this.rateMaps = const [],
    this.parts,
    this.reminderMissingDepositsEnabled,
    this.reminderDaysBefore = 3,
    this.potDistributionEnabled,
    this.savingsChallengeEnabled,
    this.contributionPerShare,
    this.fundEnabled,
    this.fundPerShare,
  });

  factory ConfigTontine.fromJson(Map<String, dynamic> json) {
    return ConfigTontine(
      id: json['id'] ?? 0,
      defaultLoanRate: json['defaultLoanRate']?.toDouble() ?? 0,
      defaultLoanDuration: json['defaultLoanDuration'],
      loopPeriod: _parseLoopPeriod(json['loopPeriod']),
      minLoanAmount: json['minLoanAmount']?.toDouble() ?? 0,
      countPersonPerMovement: json['countPersonPerMovement'] ?? 1,
      movementType: _parseMovementType(json['movementType']),
      countMaxMember: json['countMaxMember'] ?? 12,
      systemType: json['systemType'] != null
          ? systemTypeFromString(json['systemType'])
          : SystemType.PART,
      rateMaps: json['rateMaps'] is List
          ? (json['rateMaps'] as List)
              .map((rateMap) => RateMap.fromJson(
                  Map<String, dynamic>.from(rateMap as Map)))
              .toList()
          : [],
      parts: json['partOrders'] is List
          ? (json['partOrders'] as List)
              .map((part) => PartOrder.fromJson(
                  Map<String, dynamic>.from(part as Map)))
              .toList()
          : null,
      reminderMissingDepositsEnabled:
          json['reminderMissingDepositsEnabled'] as bool?,
      reminderDaysBefore: json['reminderDaysBefore'] ?? 3,
      potDistributionEnabled: json['potDistributionEnabled'] as bool?,
      savingsChallengeEnabled: json['savingsChallengeEnabled'] as bool?,
      contributionPerShare: json['contributionPerShare']?.toDouble(),
      fundEnabled: json['fundEnabled'] as bool?,
      fundPerShare: json['fundPerShare']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'defaultLoanRate': defaultLoanRate,
      'defaultLoanDuration': defaultLoanDuration,
      'loopPeriod': loopPeriod.toString(),
      'rateMaps': rateMaps.map((rateMap) => rateMap.toJson()).toList(),
      'minLoanAmount': minLoanAmount,
      'countPersonPerMovement': countPersonPerMovement,
      'movementType': movementType.toString(),
      'countMaxMember': countMaxMember,
      'systemType': systemType.value,
      'reminderMissingDepositsEnabled': reminderMissingDepositsEnabled,
      'reminderDaysBefore': reminderDaysBefore,
      'potDistributionEnabled': potDistributionEnabled,
      'savingsChallengeEnabled': savingsChallengeEnabled,
      'contributionPerShare': contributionPerShare,
      'fundEnabled': fundEnabled,
      'fundPerShare': fundPerShare,
    };
  }
}

class Tontine {
  final int id;
  final String title;
  final String? legacy;
  final List<Member> members;
  final ConfigTontine config;
  final CashFlow cashFlow;
  final List<Event> events;
  List<RapportMeeting> rapports;
  final List<Sanction> sanctions;
  final bool isSelected;
  final TontineStatus status;
  final int? parentTontineId;
  final DateTime? closedAt;
  final OpeningHistory? openingHistory;

  Tontine({
    required this.id,
    required this.title,
    this.legacy,
    required this.members,
    required this.config,
    required this.cashFlow,
    this.events = const [],
    this.rapports = const [],
    this.sanctions = const [],
    this.isSelected = false,
    this.status = TontineStatus.ACTIVE,
    this.parentTontineId,
    this.closedAt,
    this.openingHistory,
  });

  bool get isClosed => status == TontineStatus.CLOSED;
  bool get isActive => status == TontineStatus.ACTIVE;

  factory Tontine.fromJson(Map<String, dynamic> json) {
    final cashFlowJson = json['cashFlow'] ?? json['cash_flow'];
    return Tontine(
      id: json['id'],
      title: json['title']?.toString() ?? '',
      legacy: json['legacy']?.toString(),
      members: json['members'] is List
          ? (json['members'] as List)
              .map((member) =>
                  Member.fromJson(Map<String, dynamic>.from(member as Map)))
              .toList()
          : [],
      config: json['config'] is Map
          ? ConfigTontine.fromJson(
              Map<String, dynamic>.from(json['config'] as Map))
          : ConfigTontine(id: 0),
      cashFlow: cashFlowJson is Map
          ? CashFlow.fromJson(Map<String, dynamic>.from(cashFlowJson))
          : CashFlow(
              id: 0,
              amount: 0,
              currency: Currency.EUR,
              dividendes: 0,
            ),
      events: json['events'] is List
          ? (json['events'] as List)
              .map((event) => Event.fromJson(
                  Map<String, dynamic>.from(event as Map)))
              .toList()
          : [],
      rapports: json['rapports'] is List
          ? (json['rapports'] as List)
              .map((rapport) => RapportMeeting.fromJson(
                  Map<String, dynamic>.from(rapport as Map)))
              .toList()
          : [],
      sanctions: json['sanctions'] is List
          ? (json['sanctions'] as List)
              .map((sanction) => Sanction.fromJson(
                  Map<String, dynamic>.from(sanction as Map)))
              .toList()
          : [],
      status: tontineStatusFromString(json['status']),
      parentTontineId: json['parentTontineId'] ?? json['parent_tontine_id'],
      closedAt: _parseDateTime(json['closedAt'] ?? json['closed_at']),
      openingHistory: OpeningHistory.fromJson(json['openingHistory']),
    );
  }
}

DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

LoopPeriod _parseLoopPeriod(dynamic value) {
  if (value == null) return LoopPeriod.MONTHLY;
  final name = value.toString().split('.').last.toUpperCase();
  return LoopPeriod.values.firstWhere(
    (e) => e.name == name,
    orElse: () => LoopPeriod.MONTHLY,
  );
}

MovementType _parseMovementType(dynamic value) {
  if (value == null) return MovementType.ROTATIVE;
  final name = value.toString().split('.').last.toUpperCase();
  return MovementType.values.firstWhere(
    (e) => e.name == name,
    orElse: () => MovementType.ROTATIVE,
  );
}
