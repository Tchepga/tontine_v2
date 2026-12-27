import '../../../localization/l10n.dart';
enum LoopPeriod { DAILY, WEEKLY, MONTHLY }

extension LoopPeriodExtension on LoopPeriod {
  String get displayName {
    switch (this) {
      case LoopPeriod.DAILY:
        return l10n.daily;
      case LoopPeriod.WEEKLY:
        return l10n.weekly;
      case LoopPeriod.MONTHLY:
        return l10n.monthly;
    }
  }
}
