import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/deposit.dart';
import 'package:tontine_v2/src/providers/models/enum/deposit_type.dart';
import 'package:tontine_v2/src/providers/models/enum/loop_period.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/type_mouvement.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/pot_distribution.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/casflow/cashflow_view.dart';
import 'package:tontine_v2/src/screen/dashboard_view.dart';
import 'package:tontine_v2/src/screen/services/dto/pot_distribution_dto.dart';
import 'package:tontine_v2/src/screen/services/dto/tontine_dto.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';
import 'package:tontine_v2/src/screen/tontine/setting_tontine_view.dart';
import 'package:tontine_v2/src/services/reminder_scheduler.dart';
import 'package:tontine_v2/src/utils/contribution_reminders.dart';
import 'package:tontine_v2/src/utils/home_summary_utils.dart';
import 'package:tontine_v2/src/utils/pot_utils.dart';

import 'helpers/fixtures.dart';

final _awa = makeMember(id: 1, firstname: 'Awa', roles: [Role.PRESIDENT]);
final _clea = makeMember(id: 2, firstname: 'Clea');
final _sam = makeMember(id: 3, firstname: 'Sam');

/// Clea reçoit le pot en janvier, Awa en février, Sam en mars.
Tontine _tontine({
  bool? reminders = true,
  int days = 3,
  LoopPeriod loop = LoopPeriod.MONTHLY,
  bool? pot = true,
  List<DateTime>? dates,
  double cash = 1000,
}) {
  final periods = dates ??
      [
        DateTime.utc(2027, 1, 5),
        DateTime.utc(2027, 2, 5),
        DateTime.utc(2027, 3, 5),
      ];
  return makeTontine(
    members: [_awa, _clea, _sam],
    loopPeriod: loop,
    cashAmount: cash,
    parts: [
      for (final (i, m) in [_clea, _awa, _sam].indexed)
        makePartOrder(id: i + 1, order: i + 1, member: m, period: periods[i]),
    ],
    contributionPerShare: 100,
    fundEnabled: true,
    fundPerShare: 10,
    reminders: reminders,
    reminderDaysBefore: days,
    potDistributionEnabled: pot,
  );
}

Deposit _pay(Member member, DateTime date, {int id = 1}) => makeDeposit(
    id: id,
    author: member,
    amount: 110,
    fundAmount: 10,
    reasons: 'VERSEMENT',
    creationDate: date);

List<String> _reminders(Tontine tontine, DateTime now,
        {int me = 3, List<Deposit> deposits = const []}) =>
    [
      for (final r in buildContributionReminders(
        tontine: tontine,
        memberId: me,
        summary: buildHomeSummary(
            tontine: tontine,
            memberId: me,
            deposits: deposits,
            events: const [],
            now: now),
        now: now,
      ))
        '${r.at.toString().substring(0, 16)} ${r.text}',
    ];

class _Plugin implements FlutterLocalNotificationsPlugin {
  final scheduled = <int, tz.TZDateTime>{5: tz.TZDateTime.utc(2030)};

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async =>
      [for (final id in scheduled.keys) PendingNotificationRequest(id, '', '', '')];

  @override
  Future<void> cancel({required int id, String? tag}) async =>
      scheduled.remove(id);

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async =>
      scheduled[id] = scheduledDate;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth extends AuthProvider {
  final Member me;
  _Auth(this.me);
  @override
  Member? get currentUser => me;
}

class _Service extends TontineService {
  List<PotDistribution> given = [];
  CreatePotDistributionDto? sent;
  int? confirmed;
  int? deleted;

  @override
  Future<PaginatedDeposits> getDeposits(int tontineId,
          {int page = 1,
          int limit = 20,
          String? status,
          String? search,
          DepositType? type}) async =>
      PaginatedDeposits(
          items: [], total: 0, page: 1, limit: limit, hasMore: false);
  @override
  Future<Tontine?> getTontine(int id) async => null;
  @override
  Future<List<PotDistribution>> getDistributions(int tontineId) async => given;
  @override
  Future<PotDistribution> createDistribution(
      int tontineId, CreatePotDistributionDto dto) async {
    sent = dto;
    return given.isEmpty ? _given() : given.first;
  }

  @override
  Future<void> confirmDistribution(int tontineId, int id) async =>
      confirmed = id;
  @override
  Future<void> deleteDistribution(int tontineId, int id) async => deleted = id;
}

class _Tontines extends TontineProvider {
  final Tontine current;
  CreateConfigTontineDto? saved;
  _Tontines(this.current, _Service service) : super(tontineService: service);
  @override
  Tontine? get currentTontine => current;
  @override
  List<Role> rolesInCurrentTontine(int? memberId) =>
      [memberId == 1 ? Role.PRESIDENT : Role.TONTINARD];
  @override
  Future<void> loadTontines() async {}
  @override
  Future<void> updateTontineConfig(
          int tontineId, CreateConfigTontineDto dto) async =>
      saved = dto;
}

final _now = DateTime.now();
List<DateTime> get _thisMonth =>
    [for (var i = 0; i < 3; i++) DateTime.utc(_now.year, _now.month + i, 5)];

PotDistribution _given({DateTime? confirmedAt}) => PotDistribution(
    id: 7,
    amount: 200,
    currency: 'EUR',
    period: _thisMonth.first,
    distributedAt: _now,
    recipient: _clea,
    confirmedAt: confirmedAt);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '.dart_tool',
    );
  });

  group('rappels', () {
    final newYear = DateTime(2027, 1, 1, 12);

    test('un avant la date, un le lendemain, rien pour son propre pot', () {
      expect(_reminders(_tontine(), newYear), [
        '2027-01-02 09:00 Votre cotisation de 110\u00a0€ est attendue le 5 janvier.',
        '2027-01-06 09:00 La date du 5 janvier est passée. Si ce n’est pas déjà fait, pensez à verser votre cotisation.',
        '2027-02-02 09:00 Votre cotisation de 110\u00a0€ est attendue le 5 février.',
        '2027-02-06 09:00 La date du 5 février est passée. Si ce n’est pas déjà fait, pensez à verser votre cotisation.',
      ]);
    });

    test('un versement fait retire les rappels du mois', () {
      final left = _reminders(_tontine(), newYear,
          deposits: [_pay(_sam, DateTime.utc(2027, 1, 1))]);
      expect(left.map((r) => r.substring(0, 10)), ['2027-02-02', '2027-02-06']);
    });

    test('le délai déjà passé donne un rappel le jour même', () {
      final late = _reminders(_tontine(), DateTime(2027, 1, 4, 12));
      expect(late.first, startsWith('2027-01-05 09:00'));
      expect(_reminders(_tontine(), DateTime(2027, 1, 5, 12)).first,
          startsWith('2027-01-06 09:00'));
    });

    test('rien si désactivé, inconnu de l’API ou sans part', () {
      expect(_reminders(_tontine(reminders: false), newYear), isEmpty);
      expect(_reminders(_tontine(reminders: null), newYear), isEmpty);
      expect(_reminders(_tontine(), newYear, me: 9), isEmpty);
    });

    test('chaque jour : un seul rappel, le jour même', () {
      final daily = _tontine(loop: LoopPeriod.DAILY, dates: [
        DateTime.utc(2027, 1, 2),
        DateTime.utc(2027, 1, 3),
        DateTime.utc(2027, 1, 4),
      ]);
      expect(_reminders(daily, newYear).map((r) => r.substring(0, 16)),
          ['2027-01-02 09:00', '2027-01-03 09:00']);
    });

    test('la programmation remplace, sans toucher au reste', () async {
      final plugin = _Plugin();
      final scheduler = ReminderScheduler(plugin: plugin);
      ContributionReminder at(int day) =>
          ContributionReminder(DateTime(2030, 1, day, 9), 'x');
      Future<void> sync(int id, List<ContributionReminder> r, Set<int> ids) =>
          scheduler.sync(
              tontineId: id, title: 't', reminders: r, tontineIds: ids);

      await sync(1, [at(1), at(2)], {1, 2});
      await sync(2, [at(3)], {1, 2});
      expect(plugin.scheduled.keys, [5, 1000100, 1000101, 1000200]);
      expect(plugin.scheduled[1000100]!.isAtSameMomentAs(at(1).at), isTrue);
      await sync(1, [at(4)], {1, 2});
      expect(plugin.scheduled.keys.toSet(), {5, 1000100, 1000200});
      // Tontine 2 quittée.
      await sync(1, const [], {1});
      expect(plugin.scheduled.keys, [5]);
      await sync(1, [at(4)], {1});
      await scheduler.cancelAll();
      expect(plugin.scheduled.keys, [5]);
    });
  });

  group('montant proposé', () {
    final now = DateTime(2027, 1, 10);
    test('sans la cotisation que le bénéficiaire n’a pas versée', () {
      final tontine = _tontine();
      final part = tontine.config.parts!.first;
      final unpaid = suggestPot(part, tontine, const [], now)!;
      expect([unpaid.amount, unpaid.deducted], [200, 100]);
      final paid = suggestPot(
          part, tontine, [_pay(_clea, DateTime.utc(2027, 1, 2))], now)!;
      expect([paid.amount, paid.deducted], [300, 0]);
    });

    test('pot du mois précédent, pas trop ancien ni à venir', () {
      final tontine = _tontine();
      final parts = tontine.config.parts!;
      expect(suggestPot(parts.first, tontine, const [], DateTime(2027, 2, 1)),
          isNotNull);
      expect(suggestPot(parts.first, tontine, const [], DateTime(2027, 8, 1)),
          isNull);
      expect(canHandOver(parts[0], tontine, DateTime(2027, 2, 1)), isTrue);
      expect(canHandOver(parts[2], tontine, DateTime(2027, 2, 1)), isFalse);
    });
  });

  Future<(_Tontines, _Service)> open(WidgetTester tester, Widget screen,
      {Tontine? tontine, Member? me, List<PotDistribution>? given}) async {
    tester.view.physicalSize = const Size(412, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = _Service()..given = given ?? [];
    final tontines =
        _Tontines(tontine ?? _tontine(dates: _thisMonth), service);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth(me ?? _awa)),
        ChangeNotifierProvider<TontineProvider>.value(value: tontines),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => LoanProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(home: screen),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    return (tontines, service);
  }

  group('remise du pot', () {
    testWidgets('le bureau note la remise depuis l’accueil', (tester) async {
      final (_, service) = await open(tester, const DashboardView());
      await tester.tap(find.text('Noter la remise'));
      await tester.pumpAndSettle();
      expect(find.text('Pot remis à Clea Martin'), findsOneWidget);
      expect(find.textContaining('Solde de la caisse après la remise : 800'),
          findsOneWidget);

      final save = find.widgetWithText(FilledButton, 'Noter la remise');
      await tester.enterText(find.byType(TextFormField), '1001');
      await tester.tap(save);
      await tester.pump();
      expect(service.sent, isNull);
      expect(find.text('Le pot dépasse le solde de la caisse.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '200');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(service.sent!.toJson(), {
        'recipientId': 2,
        'amount': 200,
        'period': _thisMonth.first.toIso8601String(),
      });
      expect(find.byType(TextFormField), findsNothing);
    });

    testWidgets('depuis « Voir tout », seulement les passages venus',
        (tester) async {
      await open(tester, const DashboardView());
      await tester.tap(find.text('Voir tout'));
      await tester.pumpAndSettle();
      final button = find.descendant(
          of: find.byType(ListTile), matching: find.text('Noter la remise'));
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Pot remis à Clea Martin'), findsOneWidget);
    });

    testWidgets('invisible pour un membre ou si désactivée', (tester) async {
      await open(tester, const DashboardView(), me: _sam);
      expect(find.text('Noter la remise'), findsNothing);
      await open(tester, const DashboardView(),
          tontine: _tontine(dates: _thisMonth, pot: false));
      expect(find.text('Noter la remise'), findsNothing);
    });

    testWidgets('seul le bénéficiaire est invité à confirmer', (tester) async {
      await open(tester, const DashboardView(), given: [_given()]);
      expect(find.text('Confirmer la réception'), findsNothing);
      expect(find.text('Noter la remise'), findsNothing);
      expect(find.textContaining('Remis le'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      final (_, service) = await open(tester, const DashboardView(),
          me: _clea, given: [_given()]);
      await tester.tap(find.text('Confirmer la réception'));
      await tester.pump();
      expect(service.confirmed, 7);
    });

    testWidgets('la trésorerie liste les remises et permet d’annuler',
        (tester) async {
      final (_, service) =
          await open(tester, const CashflowView(), given: [_given()]);
      expect(find.text('Clea Martin, -200\u00a0€'), findsOneWidget);
      await tester.tap(find.byTooltip('Annuler la remise'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Annuler la remise'));
      await tester.pumpAndSettle();
      expect(service.deleted, 7);

      await tester.pumpWidget(const SizedBox());
      await open(tester, const CashflowView(), me: _sam, given: [_given()]);
      expect(find.text('Clea Martin, -200\u00a0€'), findsOneWidget);
      expect(find.byTooltip('Annuler la remise'), findsNothing);
    });
  });

  group('réglages', () {
    testWidgets('enregistre le délai et active la remise', (tester) async {
      final (tontines, _) = await open(tester, const SettingTontineView(),
          tontine: _tontine(pot: false));
      await tester.tap(find.text('3 jours avant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5 jours avant').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Noter les remises du pot'));
      await tester.pump();
      await tester.tap(find.text('Enregistrer les paramètres'));
      await tester.pump();
      expect(
          tontines.saved!.toJson(),
          allOf(
            containsPair('reminderMissingDepositsEnabled', true),
            containsPair('reminderDaysBefore', 5),
            containsPair('potDistributionEnabled', true),
          ));
    });

    testWidgets('masqués si l’API ne les connaît pas', (tester) async {
      await open(tester, const SettingTontineView(),
          tontine: _tontine(reminders: null, pot: null));
      expect(find.text('Rappels de cotisation'), findsNothing);
      expect(find.text('Remise du pot'), findsNothing);
    });

    testWidgets('le secrétaire désactive la tontine, pas le vice-président',
        (tester) async {
      Future<ElevatedButton> button(Role role) async {
        final me = makeMember(id: 9, roles: [role]);
        await tester.pumpWidget(const SizedBox());
        await open(tester, const SettingTontineView(),
            me: me, tontine: makeTontine(title: 'Essai', members: [me]));
        final finder = find.widgetWithText(ElevatedButton, 'Désactiver la tontine');
        await tester.ensureVisible(finder);
        return tester.widget<ElevatedButton>(finder);
      }

      expect((await button(Role.VICE_PRESIDENT)).onPressed, isNull);
      expect(
          find.text('Seuls le président et le secrétaire peuvent désactiver la tontine'),
          findsOneWidget);

      expect((await button(Role.SECRETARY)).onPressed, isNotNull);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Désactiver la tontine'));
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: find.byType(AlertDialog),
              matching: find.textContaining("Rien n'est effacé")),
          findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Désactiver'), findsOneWidget);
    });

    test('jamais envoyés à une ancienne API', () {
      final json = CreateConfigTontineDto(
        defaultLoanRate: 2,
        defaultLoanDuration: 30,
        loopPeriod: LoopPeriod.MONTHLY,
        minLoanAmount: 100,
        countPersonPerMovement: 1,
        movementType: MovementType.ROTATIVE,
        countMaxMember: 12,
        reminderDaysBefore: 3,
      ).toJson();
      expect(json.keys, isNot(contains('reminderMissingDepositsEnabled')));
      expect(json.keys, isNot(contains('reminderDaysBefore')));
      expect(json.keys, isNot(contains('potDistributionEnabled')));
      final old = ConfigTontine.fromJson({'id': 1});
      expect(old.reminderMissingDepositsEnabled, isNull);
      expect(old.potDistributionEnabled, isNull);
    });
  });
}
