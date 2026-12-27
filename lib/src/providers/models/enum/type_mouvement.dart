import '../../../localization/l10n.dart';
enum MovementType { ROTATIVE, CUMULATIVE }

extension MovementTypeExtension on MovementType {
  String get displayName {
    switch (this) {
      case MovementType.ROTATIVE:
        return l10n.rotating;
      case MovementType.CUMULATIVE:
        return l10n.cumulative;
    }
  }
}