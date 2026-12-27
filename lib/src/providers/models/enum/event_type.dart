import '../../../localization/l10n.dart';
enum EventType {
  MEETING,
  BIRTHDAY,
  WEDDING,
  PARTY,
  CONFERENCE,
  WORKSHOP,
  SEMINAR,
  FUNERAL,
  ILLNESS,
  NEWBORN,
  GRIEF,
  OTHER
}

extension EventTypeExtension on EventType {
  String get displayName {
    switch (this) {
      case EventType.MEETING:
        return l10n.meeting;
      case EventType.BIRTHDAY:
        return l10n.birthday;
      case EventType.WEDDING:
        return l10n.wedding;
      case EventType.PARTY:
        return l10n.party;
      case EventType.CONFERENCE:
        return l10n.conference;
      case EventType.WORKSHOP:
        return l10n.workshop;
      case EventType.SEMINAR:
        return l10n.seminar;
      case EventType.FUNERAL:
        return l10n.funeral;
      case EventType.ILLNESS:
        return l10n.illness;
      case EventType.NEWBORN:
        return l10n.birth;
      case EventType.GRIEF:
        return l10n.funeral;
      case EventType.OTHER:
        return l10n.other;
    }
  }
}
