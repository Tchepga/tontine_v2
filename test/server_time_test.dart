import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:tontine_v2/src/providers/models/notification_tontine.dart';
import 'package:tontine_v2/src/providers/models/rapport_meeting.dart';

/// Les heures créées par le serveur arrivent en UTC et doivent s'afficher à
/// l'heure du téléphone, quel que soit son fuseau.
void main() {
  // En hiver puis en été, pour couvrir le changement d'heure.
  for (final instant in [
    DateTime.utc(2026, 12, 27, 16, 30),
    DateTime.utc(2026, 7, 14, 22, 30),
  ]) {
    final expected = DateFormat('dd/MM/yyyy HH:mm').format(instant.toLocal());

    test('rapport du $instant', () {
      final rapport = RapportMeeting.fromJson({
        'id': 1,
        'title': 'Réunion',
        'content': '',
        'author': {'firstname': 'Awa', 'lastname': 'Ndiaye'},
        'createdAt': instant.toIso8601String(),
        'updatedAt': instant.toIso8601String(),
      });
      expect(rapport.createdAt.isUtc, isFalse);
      expect(rapport.createdAt.isAtSameMomentAs(instant), isTrue);
      expect(rapport.updatedAt!.isUtc, isFalse);
      expect(DateFormat('dd/MM/yyyy HH:mm').format(rapport.createdAt), expected);
    });

    test('notification du $instant', () {
      final notification = NotificationTontine.fromJson({
        'id': 1,
        'message': 'Nouveau versement',
        'type': 'deposit',
        'createdAt': instant.toIso8601String(),
        'isRead': false,
        'target': null,
        'tontineId': 1,
      });
      expect(notification.formattedDate, expected);
    });
  }

  test('à Paris, 16:30 UTC s\'affiche 17:30 en hiver', () {
    final rapport = RapportMeeting.fromJson({
      'id': 1,
      'title': 'Réunion',
      'content': '',
      'author': {'firstname': 'Awa', 'lastname': 'Ndiaye'},
      'createdAt': '2026-12-27T16:30:00.000Z',
    });
    expect(DateFormat('HH:mm').format(rapport.createdAt), '17:30');
  },
      skip: DateTime(2026, 12, 27).timeZoneOffset != const Duration(hours: 1)
          ? 'Fuseau différent de Paris'
          : false);
}
