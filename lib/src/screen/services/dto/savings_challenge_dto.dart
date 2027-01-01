import 'package:intl/intl.dart';

import '../../../providers/models/savings_challenge.dart';

class CreateSavingsChallengeDto {
  final String title;
  final double firstAmount;
  final double increment;
  final int stepCount;
  final SavingsRhythm rhythm;
  final DateTime startDate;

  CreateSavingsChallengeDto({
    required this.title,
    required this.firstAmount,
    required this.increment,
    required this.stepCount,
    required this.rhythm,
    required this.startDate,
  });

  Map<String, dynamic> toJson() => {
        'title': title.trim(),
        'firstAmount': firstAmount,
        'increment': increment,
        'stepCount': stepCount,
        'rhythm': rhythm.name,
        // Sans heure : le jour ne doit pas changer avec le fuseau.
        'startDate': DateFormat('yyyy-MM-dd', 'en_US').format(startDate),
      };
}
