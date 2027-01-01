import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logging/logging.dart';
import 'package:timezone/timezone.dart' as tz;

import '../localization/l10n.dart';
import '../utils/contribution_reminders.dart';
import 'local_notification_service.dart';

/// Programme les rappels de cotisation sur ce téléphone. Ils s'affichent sans
/// réseau et application fermée.
class ReminderScheduler {
  ReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ??
            LocalNotificationService().flutterLocalNotificationsPlugin;

  static ReminderScheduler instance = ReminderScheduler();

  final FlutterLocalNotificationsPlugin _plugin;
  final _logger = Logger('ReminderScheduler');
  Future<void> _last = Future.value();

  // Les autres notifications comptent à partir de 0.
  static const _firstId = 1000000;
  static const _idsPerTontine = 100;

  static int _idOf(int tontineId, int index) =>
      _firstId + tontineId * _idsPerTontine + index;

  /// Remplace les rappels de [tontineId] et retire ceux des tontines absentes
  /// de [tontineIds], que le membre a quittées.
  Future<void> sync({
    required int tontineId,
    required String title,
    required List<ContributionReminder> reminders,
    required Set<int> tontineIds,
  }) =>
      _queue(() async {
        await _cancel(
            (id) => id == tontineId || !tontineIds.contains(id));
        for (final (i, reminder) in reminders.take(_idsPerTontine).indexed) {
          await _plugin.zonedSchedule(
            id: _idOf(tontineId, i),
            title: title,
            body: reminder.text,
            // Un instant précis : le fuseau du téléphone n'est pas nécessaire.
            scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                'tontine_notifications',
                l10n.tontineNotifications,
                channelDescription: l10n.notificationsAboutTontineEvents,
                importance: Importance.high,
                priority: Priority.high,
                icon: '@mipmap/ic_launcher',
                styleInformation: const BigTextStyleInformation(''),
              ),
              iOS: const DarwinNotificationDetails(),
              macOS: const DarwinNotificationDetails(),
            ),
            // À quelques minutes près, sans permission d'alarme exacte.
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: '/dashboard',
          );
        }
      });

  /// À la déconnexion : ce téléphone ne doit plus rien rappeler.
  Future<void> cancelAll() => _queue(() => _cancel((_) => true));

  Future<void> _cancel(bool Function(int tontineId) matches) async {
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id < _firstId) continue;
      if (matches((pending.id - _firstId) ~/ _idsPerTontine)) {
        await _plugin.cancel(id: pending.id);
      }
    }
  }

  /// L'une après l'autre. Un échec ne bloque ni l'écran ni la suite.
  Future<void> _queue(Future<void> Function() action) =>
      _last = _last.then((_) => action()).catchError((Object e) {
        _logger.warning('Contribution reminders not updated: $e');
      });
}
