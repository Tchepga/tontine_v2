import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/deposit.dart';
import 'package:tontine_v2/src/providers/models/enum/deposit_type.dart';
import 'package:tontine_v2/src/providers/models/enum/loop_period.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/type_mouvement.dart';
import 'package:tontine_v2/src/providers/models/home_summary.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/casflow/cashflow_view.dart';
import 'package:tontine_v2/src/screen/casflow/edit_mouvement.dart';
import 'package:tontine_v2/src/screen/services/dto/deposit_dto.dart';
import 'package:tontine_v2/src/screen/services/dto/tontine_dto.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';
import 'package:tontine_v2/src/screen/tontine/setting_tontine_view.dart';
import 'package:tontine_v2/src/utils/fund_rule.dart';
import 'package:tontine_v2/src/utils/home_summary_utils.dart';
import 'package:tontine_v2/src/utils/money_utils.dart';

import 'helpers/fixtures.dart';

final _now = DateTime.now();
DateTime _day(int months, int day) =>
    DateTime.utc(_now.year, _now.month + months, day);

final _awa = makeMember(id: 1, firstname: 'Awa', roles: [Role.PRESIDENT]);
final _clea = makeMember(id: 2, firstname: 'Clea');

/// Awa a deux parts. Clea reçoit le pot du mois.
Tontine _tontine({
  double? contribution = 100,
  bool? enabled = true,
  double? fund = 10,
}) =>
    makeTontine(
      members: [_awa, _clea],
      parts: [
        makePartOrder(id: 1, order: 1, member: _clea, period: _day(0, 28)),
        makePartOrder(id: 2, order: 2, member: _awa, period: _day(1, 28)),
        makePartOrder(id: 3, order: 3, member: _awa, period: _day(2, 28)),
      ],
      contributionPerShare: contribution,
      fundEnabled: enabled,
      fundPerShare: fund,
    );

Deposit _pay(Member member, double amount, double fund,
        {int id = 1, String reasons = 'VERSEMENT'}) =>
    makeDeposit(
        id: id,
        author: member,
        amount: amount,
        fundAmount: fund,
        reasons: reasons,
        creationDate: _day(0, 1));

HomeSummary _home(Tontine tontine, List<Deposit> deposits, {int me = 1}) =>
    buildHomeSummary(
      tontine: tontine,
      memberId: me,
      deposits: deposits,
      events: const [],
      now: _now,
    );

class _Auth extends AuthProvider {
  final Member me;
  _Auth(this.me);
  @override
  Member? get currentUser => me;
}

class _Service extends TontineService {
  List<Deposit> deposits = [];
  double? fundTotal;

  @override
  Future<PaginatedDeposits> getDeposits(int tontineId,
      {int page = 1,
      int limit = 20,
      String? status,
      String? search,
      DepositType? type}) async {
    final items = status == 'PENDING' ? <Deposit>[] : deposits;
    return PaginatedDeposits(
        items: items,
        total: items.length,
        page: 1,
        limit: limit,
        hasMore: false,
        fundTotal: fundTotal);
  }
}

class _Tontines extends TontineProvider {
  final Tontine current;
  CreateConfigTontineDto? saved;
  CreateDepositDto? created;
  _Tontines(this.current, _Service service) : super(tontineService: service);

  @override
  Tontine? get currentTontine => current;
  @override
  Future<void> getCurrentTontine() async {}
  @override
  Future<void> loadTontines() async {}
  @override
  Future<void> updateTontineConfig(
          int tontineId, CreateConfigTontineDto dto) async =>
      saved = dto;
  @override
  Future<void> createDeposit(int tontineId, CreateDepositDto dto) async =>
      created = dto;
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

  test('le fonds s\'ajoute à la cotisation', () {
    final share = shareAmountsOf(_tontine().config)!;
    expect([share.contribution, share.fund, share.total], [100, 10, 110]);
    expect(shareAmountsOf(_tontine(contribution: null, enabled: false).config),
        isNull);
    expect(shareAmountsOf(_tontine(enabled: false).config)!.total, 100);
  });

  test('les centimes sont acceptés dans les formulaires', () {
    expect(MoneyUtils.parseToApiAmount('110,50', allowDecimals: true), 110.5);
    expect(MoneyUtils.validateAmountInput('0,001', allowDecimals: true),
        isNotNull);
    expect(MoneyUtils.validateAmountInput('110,50'), isNotNull);
  });

  test('une ancienne API ne reçoit jamais les réglages du fonds', () {
    CreateConfigTontineDto dto(bool? enabled) => CreateConfigTontineDto(
          defaultLoanRate: 2,
          defaultLoanDuration: 30,
          loopPeriod: LoopPeriod.MONTHLY,
          minLoanAmount: 100,
          countPersonPerMovement: 1,
          movementType: MovementType.ROTATIVE,
          countMaxMember: 12,
          fundEnabled: enabled,
        );
    expect(dto(null).toJson().keys, isNot(contains('fundEnabled')));
    expect(dto(false).toJson(), containsPair('contributionPerShare', null));
    expect(ConfigTontine.fromJson({'id': 1}).fundEnabled, isNull);
  });

  group('accueil', () {
    test('les réglages remplacent les périodes passées, pot sans le fonds', () {
      final home = _home(_tontine(), const []);
      expect(home.mine!.contribution.expected, 200);
      expect(home.mine!.fund.expected, 20);
      expect(home.current!.pot, 300);
    });

    test('un versement de 220 € paie la cotisation et le fonds', () {
      final mine = _home(_tontine(), [_pay(_awa, 220, 20)]).mine!;
      expect(mine.status, ContributionStatus.paid);
      expect(mine.contribution.validated, 200);
      expect(mine.fund.missing, 0);
    });

    test('le bénéficiaire ne doit que le fonds', () {
      final due = _home(_tontine(), const [], me: 2).mine!;
      expect(due.status, ContributionStatus.included);
      expect(due.fund.missing, 10);
      final paid = _home(_tontine(), [_pay(_clea, 10, 10)], me: 2).mine!;
      expect(paid.status, ContributionStatus.included);
      expect(paid.fund.missing, 0);
    });

    test('un ancien versement « Fond » compte pour le fonds', () {
      final mine = _home(_tontine(), [
        _pay(_awa, 200, 0),
        _pay(_awa, 20, 0, id: 2, reasons: 'Fond Mai 2026'),
      ]).mine!;
      expect(mine.status, ContributionStatus.paid);
      expect(mine.fund.missing, 0);
    });
  });

  Future<_Tontines> open(WidgetTester tester, Widget screen,
      {Tontine? tontine,
      Member? me,
      List<Deposit> deposits = const [],
      double? fundTotal}) async {
    tester.view.physicalSize = const Size(412, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = _Service()
      ..deposits = deposits
      ..fundTotal = fundTotal;
    final tontines = _Tontines(tontine ?? _tontine(), service);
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
    return tontines;
  }

  String amountIn(WidgetTester tester) => tester
      .widget<TextFormField>(find.byType(TextFormField).first)
      .controller!
      .text;

  group('formulaire de versement', () {
    testWidgets('prérempli avec le détail', (tester) async {
      await open(tester, const EditMouvement());
      expect(amountIn(tester), '220');
      expect(find.text('200\u00a0€ de cotisation + 20\u00a0€ de fonds'),
          findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '50,50');
      await tester.pump();
      expect(find.text('30,50\u00a0€ de cotisation + 20\u00a0€ de fonds'),
          findsOneWidget);
    });

    testWidgets('propose le reste après un premier versement', (tester) async {
      await open(tester, const EditMouvement(),
          deposits: [_pay(_awa, 100, 20)]);
      expect(amountIn(tester), '120');
      expect(find.textContaining('de fonds'), findsNothing);
    });

    testWidgets('propose le fonds seul au bénéficiaire', (tester) async {
      await open(tester, const EditMouvement(), me: _clea);
      expect(amountIn(tester), '10');
    });

    testWidgets('sans réglage, rien ne change', (tester) async {
      await open(tester, const EditMouvement(),
          tontine: _tontine(contribution: null, enabled: null, fund: null),
          deposits: [_pay(_awa, 90, 0)]);
      expect(amountIn(tester), '90');
      expect(find.textContaining('de fonds'), findsNothing);
    });
  });

  testWidgets('la trésorerie montre le fonds à part', (tester) async {
    await open(tester, const CashflowView(), fundTotal: 30, deposits: [
      _pay(_awa, 220, 20),
      _pay(_clea, 10, 0, id: 2, reasons: 'FOND'),
      _pay(_clea, 50, 0, id: 3, reasons: 'SANCTION'),
    ]);
    expect(find.text('dont 30\u00a0€ de fonds'), findsOneWidget);
    expect(find.text('dont 20\u00a0€ de fonds'), findsOneWidget);

    final chip = find.widgetWithText(ChoiceChip, 'Fonds');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();
    expect(find.text('+30\u00a0€'), findsOneWidget);
    expect(find.text('+20\u00a0€'), findsOneWidget);
    expect(find.text('+10\u00a0€'), findsOneWidget);
    expect(find.text('+50\u00a0€'), findsNothing);
  });

  group('réglages', () {
    testWidgets('activer le fonds demande un montant', (tester) async {
      final tontines = await open(tester, const SettingTontineView(),
          tontine: _tontine(enabled: false, fund: null));
      await tester.tap(find.text('Activer le fonds'));
      await tester.pump();
      await tester.tap(find.text('Enregistrer les paramètres'));
      await tester.pump();
      expect(tontines.saved, isNull);

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Fonds par part'), '10,5');
      await tester.pump();
      expect(find.textContaining('Chaque part verse 110,50\u00a0€'),
          findsOneWidget);
      await tester.tap(find.text('Enregistrer les paramètres'));
      await tester.pump();
      expect(tontines.saved!.fundEnabled, isTrue);
      expect(tontines.saved!.fundPerShare, 10.5);
      expect(tontines.saved!.contributionPerShare, 100);
    });

    testWidgets('masqués si l\'API ne les connaît pas', (tester) async {
      await open(tester, const SettingTontineView(),
          tontine: _tontine(contribution: null, enabled: null, fund: null));
      expect(find.text('Activer le fonds'), findsNothing);
    });
  });
}
