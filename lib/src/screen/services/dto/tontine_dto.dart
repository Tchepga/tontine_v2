import 'package:tontine_v2/src/screen/services/dto/member_dto.dart';

import '../../../providers/models/enum/currency.dart';
import '../../../providers/models/enum/loop_period.dart';
import '../../../providers/models/enum/type_mouvement.dart';
import '../../../providers/models/enum/system_type.dart';
import '../../../providers/models/tontine.dart';

class PartOrderDto {
  final int order;
  final int memberId;
  final DateTime? period;

  PartOrderDto({required this.order, required this.memberId, this.period});

  Map<String, dynamic> toJson() {
    return {
      'order': order,
      'memberId': memberId,
      'period': period?.toIso8601String(),
    };
  }
}

class CreateConfigTontineDto {
  final double defaultLoanRate;
  final int defaultLoanDuration;
  final LoopPeriod loopPeriod;
  final double minLoanAmount;
  final int countPersonPerMovement;
  final MovementType movementType;
  /// `null` : non envoyé, l'API garde les taux enregistrés.
  final List<RateMap>? rateMaps;
  final int countMaxMember;
  final SystemType systemType;
  final List<PartOrderDto>? parts;

  /// `null` : non envoyé, une ancienne API refuserait ces réglages.
  final bool? reminderMissingDepositsEnabled;
  final int? reminderDaysBefore;
  final bool? potDistributionEnabled;
  final bool? savingsChallengeEnabled;

  /// `null` : réglages du fonds non envoyés, une ancienne API les refuserait.
  final bool? fundEnabled;
  final double? contributionPerShare;
  final double? fundPerShare;

  CreateConfigTontineDto({
    required this.defaultLoanRate,
    required this.defaultLoanDuration,
    required this.loopPeriod,
    required this.minLoanAmount,
    required this.countPersonPerMovement,
    required this.movementType,
    this.rateMaps = const [],
    required this.countMaxMember,
    this.systemType = SystemType.PART,
    this.parts,
    this.reminderMissingDepositsEnabled,
    this.reminderDaysBefore,
    this.potDistributionEnabled,
    this.savingsChallengeEnabled,
    this.fundEnabled,
    this.contributionPerShare,
    this.fundPerShare,
  });

  Map<String, dynamic> toJson() {
    return {
      'defaultLoanRate': defaultLoanRate,
      'defaultLoanDuration': defaultLoanDuration,
      'loopPeriod': loopPeriod.toString().split('.').last,
      'minLoanAmount': minLoanAmount,
      'countPersonPerMovement': countPersonPerMovement,
      'movementType': movementType.toString().split('.').last,
      if (rateMaps != null)
        'rateMaps': rateMaps!.map((rateMap) => rateMap.toJson()).toList(),
      'countMaxMember': countMaxMember,
      'systemType': systemType.value,
      if (fundEnabled != null) ...{
        'fundEnabled': fundEnabled,
        'contributionPerShare': contributionPerShare,
        'fundPerShare': fundPerShare,
      },
      if (reminderMissingDepositsEnabled != null) ...{
        'reminderMissingDepositsEnabled': reminderMissingDepositsEnabled,
        'reminderDaysBefore': ?reminderDaysBefore,
      },
      'potDistributionEnabled': ?potDistributionEnabled,
      'savingsChallengeEnabled': ?savingsChallengeEnabled,
      if (parts != null) 'parts': parts!.map((part) => part.toJson()).toList(),
    };
  }
}

class CreateTontineDto {
  final String title;
  final List<CreateMemberDto> memberDtos;
  final CreateConfigTontineDto config;
  final Currency currency;

  CreateTontineDto({
    required this.title,
    required this.memberDtos,
    required this.config,
    required this.currency,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title.trim(),
      'members': memberDtos.map((memberDto) => memberDto.toJson()).toList(),
      'config': config.toJson(),
      'currency': currency.toString().split('.').last,
    };
  }
}
