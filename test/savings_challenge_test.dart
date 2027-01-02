import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/deposit.dart';
import 'package:tontine_v2/src/providers/models/enum/currency.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/savings_challenge.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/dashboard_view.dart';
import 'package:tontine_v2/src/screen/savings/savings_challenge_view.dart';
import 'package:tontine_v2/src/screen/services/dto/savings_challenge_dto.dart';
import 'package:tontine_v2/src/screen/services/dto/tontine_dto.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';
import 'package:tontine_v2/src/screen/tontine/setting_tontine_view.dart';

import 'helpers/fixtures.dart';

final _awa = makeMember(id: 1, firstname: 'Awa', roles: [Role.PRESIDENT]);
final _clea = makeMember(id: 2, firstname: 'Clea');
final _sam = makeMember(id: 3, firstname: 'Sam');

Tontine _tontine({bool? enabled = true}) => makeTontine(
    members: [_awa, _clea, _sam], savingsChallengeEnabled: enabled);

/// Commencé il y a 15 jours : trois semaines entamées.
SavingsChallenge _challenge({
  DateTime? start,
  DateTime? stoppedAt,
  SavingsRhythm rhythm = SavingsRhythm.WEEKLY,
  double first = 500,
  double increment = 500,
  int count = 52,
}) {
  final now = DateTime.now();
  return SavingsChallenge(
    id: 7,
    title: 'Défi de Noël',
    firstAmount: first,
    increment: increment,
    stepCount: count,
    rhythm: rhythm,
    startDate: start ?? DateTime(now.year, now.month, now.day - 15),
    currency: Currency.FCFA,
    stoppedAt: stoppedAt,
    participants: [
      SavingsParticipant(member: _sam, steps: {1}),
      SavingsParticipant(member: _clea, steps: {1, 2}),
    ],
  );
}

class _Auth extends AuthProvider {
  final Member me;
  _Auth(this.me);
  @override
  Member? get currentUser => me;
}

class _Service extends TontineService {
  List<SavingsChallenge> challenges = [];
  final calls = <String>[];
  CreateSavingsChallengeDto? created;

  Future<List<SavingsChallenge>> _call(String name) async {
    calls.add(name);
    return challenges;
  }

  @override
  Future<List<SavingsChallenge>> getSavingsChallenges(int tontineId) =>
      _call('get');
  @override
  Future<List<SavingsChallenge>> createSavingsChallenge(
      int tontineId, CreateSavingsChallengeDto dto) {
    created = dto;
    return _call('create');
  }

  @override
  Future<List<SavingsChallenge>> stopSavingsChallenge(int t, int id) =>
      _call('stop $id');
  @override
  Future<List<SavingsChallenge>> joinSavingsChallenge(int t, int id) =>
      _call('join $id');
  @override
  Future<List<SavingsChallenge>> leaveSavingsChallenge(int t, int id) =>
      _call('leave $id');
  @override
  Future<List<SavingsChallenge>> setSavingsStep(
          int t, int id, int step, bool done) =>
      _call('step $id $step $done');
}

class _Tontines extends TontineProvider {
  final Tontine current;
  CreateConfigTontineDto? saved;
  _Tontines(this.current, _Service service) : super(tontineService: service);
  @override
  Tontine? get currentTontine => current;
  @override
  List<Deposit>? get homeDeposits => const [];
  @override
  Future<void> loadHomeDeposits() async {}
  @override
  Future<void> loadTontines() async {}
  @override
  Future<void> updateTontineConfig(
          int tontineId, CreateConfigTontineDto dto) async =>
      saved = dto;
}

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

  group('calculs', () {
    test('montants, objectif et total mis de côté', () {
      final challenge = _challenge();
      expect(challenge.amountOf(1), 500);
      expect(challenge.amountOf(52), 26000);
      expect(challenge.goal, 689000);
      expect(challenge.savedFor({1, 3}), 2000);
      expect(_challenge(first: 0.1, increment: 0.1, count: 3).goal, 0.6);
    });

    test('mêmes dates que l’API', () {
      final weekly = _challenge(start: DateTime(2027, 1, 4));
      expect(weekly.stepStart(52), DateTime(2027, 12, 27));
      final monthly = _challenge(
          start: DateTime(2027, 1, 31), rhythm: SavingsRhythm.MONTHLY);
      expect(monthly.stepStart(2), DateTime(2027, 2, 28));
      expect(monthly.stepStart(3), DateTime(2027, 3, 31));
      expect(monthly.stepStart(13), DateTime(2028, 1, 31));
    });

    test('étapes commencées et fin du défi', () {
      final challenge = _challenge(start: DateTime(2027, 1, 4), count: 2);
      expect(challenge.startedSteps(DateTime(2027, 1, 3, 23)), 0);
      expect(challenge.startedSteps(DateTime(2027, 1, 4)), 1);
      expect(challenge.isOver(DateTime(2027, 1, 17, 23)), isFalse);
      expect(challenge.isOver(DateTime(2027, 1, 18)), isTrue);
      expect(challenge.startedSteps(DateTime(2028)), 2);
    });

    test('lit la réponse de l’API et envoie un jour sans heure', () {
      final read = SavingsChallenge.fromJson({
        'id': 1,
        'title': 'Défi',
        'firstAmount': 500,
        'increment': 0,
        'stepCount': 12,
        'rhythm': 'MONTHLY',
        'startDate': '2027-01-04',
        'currency': 'FCFA',
        'stoppedAt': null,
        'participants': [
          {
            'member': {'id': 2, 'firstname': 'Clea', 'lastname': 'C'},
            'steps': [1, 2],
          },
        ],
      });
      expect(read.startDate, DateTime(2027, 1, 4));
      expect(read.participant(2)!.steps, {1, 2});
      final json = CreateSavingsChallengeDto(
        title: ' Défi ',
        firstAmount: 500,
        increment: 0,
        stepCount: 12,
        rhythm: SavingsRhythm.MONTHLY,
        startDate: DateTime(2027, 1, 4),
      ).toJson();
      expect(json['startDate'], '2027-01-04');
      expect(json['title'], 'Défi');
      expect(json['rhythm'], 'MONTHLY');
    });
  });

  Future<(_Tontines, _Service)> open(WidgetTester tester, Widget screen,
      {Tontine? tontine,
      Member? me,
      List<SavingsChallenge> challenges = const []}) async {
    tester.view.physicalSize = const Size(412, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    final service = _Service()..challenges = challenges;
    final tontines = _Tontines(tontine ?? _tontine(), service);
    await tontines.loadSavingsChallenges();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth(me ?? _awa)),
        ChangeNotifierProvider<TontineProvider>.value(value: tontines),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => LoanProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        home: screen,
        routes: {
          SavingsChallengeView.routeName: (_) => const SavingsChallengeView(),
        },
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    return (tontines, service);
  }

  group('accueil', () {
    testWidgets('rien ni appel à l’API si désactivé', (tester) async {
      for (final enabled in [false, null]) {
        final (_, service) = await open(tester, const DashboardView(),
            tontine: _tontine(enabled: enabled), challenges: [_challenge()]);
        expect(find.text('Défi de Noël'), findsNothing);
        expect(find.text('Lancer un défi'), findsNothing);
        expect(service.calls, isEmpty);
      }
    });

    testWidgets('seul le bureau peut lancer un défi', (tester) async {
      await open(tester, const DashboardView(), me: _sam);
      expect(find.text('Lancer un défi'), findsNothing);

      final (_, service) = await open(tester, const DashboardView());
      await tester.tap(find.text('Lancer un défi'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.tap(find.text('Lancer le défi'));
      await tester.pump();
      expect(service.created, isNull);

      await tester.enterText(fields.at(1), '500');
      await tester.enterText(fields.at(2), '500');
      await tester.pump();
      expect(find.textContaining('Objectif de chacun : 689'), findsOneWidget);
      await tester.tap(find.text('Lancer le défi'));
      await tester.pumpAndSettle();
      expect(service.created!.toJson(), containsPair('stepCount', 52));
      expect(service.created!.increment, 500);
      expect(find.text('Lancer le défi'), findsNothing);
    });

    testWidgets('résume mon avancée et ouvre le défi', (tester) async {
      await open(tester, const DashboardView(),
          me: _clea, challenges: [_challenge()]);
      expect(find.text('Semaine 3 sur 52'), findsOneWidget);
      expect(find.textContaining('Vous avez mis de côté 1'), findsOneWidget);
      await tester.tap(find.text('Défi de Noël'));
      await tester.pumpAndSettle();
      expect(find.text('L’avancée de tous'), findsOneWidget);
    });
  });

  group('page du défi', () {
    testWidgets('participer, après avoir lu qui verra quoi', (tester) async {
      final (_, service) = await open(tester, const SavingsChallengeView(),
          challenges: [_challenge()]);
      expect(find.textContaining('verront les étapes'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      await tester.tap(find.text('Participer'));
      await tester.pumpAndSettle();
      expect(service.calls.last, 'join 7');
    });

    testWidgets('je coche mes semaines, les autres sont en lecture seule',
        (tester) async {
      final (_, service) = await open(tester, const SavingsChallengeView(),
          me: _clea, challenges: [_challenge()]);
      // Trois semaines commencées, aucune à venir.
      expect(find.byType(CheckboxListTile), findsNWidgets(3));
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(service.calls.last, 'step 7 3 true');
      await tester.tap(find.byType(CheckboxListTile).last);
      await tester.pumpAndSettle();
      expect(service.calls.last, 'step 7 1 false');
      expect(find.text('Sam Martin'), findsOneWidget);
      expect(find.textContaining('cochées : 1 sur 52'), findsOneWidget);
      expect(find.text('Arrêter le défi'), findsNothing);
    });

    testWidgets('une semaine oubliée reste visible', (tester) async {
      final now = DateTime.now();
      await open(tester, const SavingsChallengeView(), me: _sam, challenges: [
        _challenge(start: DateTime(now.year, now.month, now.day - 70)),
      ]);
      // 11 semaines commencées, seule la première est cochée.
      expect(find.byType(CheckboxListTile), findsNWidgets(10));
      await tester.tap(find.text('Voir tout'));
      await tester.pump();
      expect(find.byType(CheckboxListTile), findsNWidgets(11));
    });

    testWidgets('quitter et arrêter demandent confirmation', (tester) async {
      final (_, service) = await open(tester, const SavingsChallengeView(),
          me: _clea, challenges: [_challenge()]);
      await tester.tap(find.text('Quitter le défi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Garder'));
      await tester.pumpAndSettle();
      expect(service.calls, ['get']);

      final (_, other) = await open(tester, const SavingsChallengeView(),
          challenges: [_challenge()]);
      await tester.tap(find.text('Arrêter le défi'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Arrêter le défi'));
      await tester.pumpAndSettle();
      expect(other.calls.last, 'stop 7');
    });

    testWidgets('un défi arrêté ne se coche plus', (tester) async {
      await open(tester, const SavingsChallengeView(),
          me: _clea, challenges: [_challenge(stoppedAt: DateTime.now())]);
      expect(find.text('Arrêté'), findsOneWidget);
      expect(
          tester
              .widget<CheckboxListTile>(find.byType(CheckboxListTile).first)
              .onChanged,
          isNull);
    });
  });

  testWidgets('réglage : activé par le président, masqué si inconnu',
      (tester) async {
    final (tontines, _) = await open(tester, const SettingTontineView(),
        tontine: _tontine(enabled: false));
    await tester.tap(find.text('Proposer des défis d’épargne'));
    await tester.pump();
    await tester.tap(find.text('Enregistrer les paramètres'));
    await tester.pump();
    expect(tontines.saved!.toJson(),
        containsPair('savingsChallengeEnabled', true));

    await open(tester, const SettingTontineView(),
        tontine: _tontine(enabled: null));
    expect(find.text('Proposer des défis d’épargne'), findsNothing);
  });
}
