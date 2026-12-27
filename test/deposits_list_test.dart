import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/models/deposit.dart';
import 'package:tontine_v2/src/providers/models/enum/currency.dart';
import 'package:tontine_v2/src/providers/models/enum/deposit_type.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/status_deposit.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/casflow/cashflow_view.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';
import 'package:tontine_v2/src/utils/currency_utils.dart';
import 'package:tontine_v2/src/utils/deposit_grouping.dart';
import 'package:tontine_v2/src/utils/deposit_kind.dart';

import 'helpers/fixtures.dart';

typedef _Call = ({int page, String? search, DepositType? type, String? status});

class _FakeService extends TontineService {
  final calls = <_Call>[];
  FutureOr<PaginatedDeposits> Function(_Call call) answer =
      (_) => _page(const []);

  @override
  Future<PaginatedDeposits> getDeposits(
    int tontineId, {
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
    DepositType? type,
  }) async {
    final call = (page: page, search: search, type: type, status: status);
    calls.add(call);
    return await answer(call);
  }
}

class _FakeProvider extends TontineProvider {
  _FakeProvider(_FakeService service) : super(tontineService: service);

  @override
  Tontine? get currentTontine => makeTontine(cashAmount: 3475.24);

  @override
  List<Role> rolesInCurrentTontine(int? memberId) => [Role.ACCOUNT_MANAGER];

  @override
  Future<void> loadTontines() async {}

  @override
  Future<void> loadContributions(int tontineId) async {}
}

PaginatedDeposits _page(List<Deposit> items,
        {int page = 1, int? total, bool hasMore = false}) =>
    PaginatedDeposits(
      items: items,
      total: total ?? items.length,
      page: page,
      limit: 20,
      hasMore: hasMore,
    );

List<Deposit> _deposits(int from, int count, {DateTime? date}) => [
      for (var i = from; i < from + count; i++)
        makeDeposit(
          id: i,
          author: makeMember(id: i, firstname: 'Membre$i'),
          creationDate: date,
        ),
    ];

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

  group('chargement', () {
    late _FakeService service;
    late TontineProvider provider;
    setUp(() {
      service = _FakeService();
      provider = TontineProvider(tontineService: service);
    });

    test('la dernière recherche gagne, même si la première répond après',
        () async {
      final slow = Completer<PaginatedDeposits>();
      service.answer = (call) =>
          call.search == 'al' ? slow.future : _page(_deposits(2, 1));

      final first = provider.loadDeposits(1, search: 'al');
      await provider.loadDeposits(1, search: 'albert');
      slow.complete(_page(_deposits(1, 1)));
      await first;

      expect(provider.deposits.map((d) => d.id), [2]);
      expect(provider.loadingDeposits, isFalse);
    });

    test('si le total change entre deux pages, la liste est relue', () async {
      service.answer = (call) => call.page == 1
          ? _page(_deposits(1, 20), total: 39, hasMore: true)
          : _page(_deposits(22, 18), page: 2, total: 38);
      await provider.loadDeposits(1);
      await provider.loadMoreDeposits(1);
      expect(service.calls.map((c) => c.page), [1, 2, 1]);
    });

    test('la suite en échec garde la liste et le signale', () async {
      service.answer = (call) => call.page == 1
          ? _page(_deposits(1, 20), total: 39, hasMore: true)
          : throw Exception('500');
      await provider.loadDeposits(1);
      await provider.loadMoreDeposits(1);
      expect(provider.deposits, hasLength(20));
      expect(provider.moreDepositsError, isTrue);
    });

    test('une ligne déjà reçue n\'apparaît pas deux fois', () async {
      service.answer = (call) => call.page == 1
          ? _page(_deposits(1, 20), total: 39, hasMore: true)
          : _page(_deposits(20, 20), page: 2, total: 39);
      await provider.loadDeposits(1);
      await provider.loadMoreDeposits(1);

      expect(provider.deposits.map((d) => d.id),
          [for (var i = 1; i <= 39; i++) i]);
    });

    test('la suite d\'une ancienne liste est ignorée', () async {
      final slow = Completer<PaginatedDeposits>();
      service.answer = (call) => call.page == 2
          ? slow.future
          : _page(_deposits(call.search == null ? 1 : 500, 1), hasMore: true);
      await provider.loadDeposits(1);
      final more = provider.loadMoreDeposits(1);
      await provider.loadDeposits(1, search: 'x');
      slow.complete(_page(_deposits(50, 5), page: 2));
      await more;

      expect(provider.deposits.map((d) => d.id), [500]);
    });

    test('un échec est signalé, puis effacé au succès', () async {
      service.answer = (_) => throw Exception('500');
      await provider.loadDeposits(1);
      expect(provider.depositsError, isTrue);

      service.answer = (_) => _page(_deposits(1, 1));
      await provider.loadDeposits(1);
      expect(provider.depositsError, isFalse);
      expect(provider.deposits, hasLength(1));
    });

    test('le graphique ne garde que les versements validés de l\'année',
        () async {
      service.answer = (_) => _page([
            makeDeposit(id: 1, creationDate: DateTime.utc(2026, 5)),
            makeDeposit(
                id: 2,
                creationDate: DateTime.utc(2026, 4),
                status: StatusDeposit.PENDING),
            makeDeposit(id: 3, creationDate: DateTime.utc(2025, 12, 31)),
          ]);
      await provider.loadDepositsForYear(1, 2026);
      expect(provider.chartDeposits.map((d) => d.id), [1]);
    });

    test('tous les versements en attente sont chargés', () async {
      service.answer = (call) => _page(_deposits(call.page * 1000, 100),
          page: call.page, hasMore: call.page < 2);
      await provider.loadPendingDeposits(1);
      expect(provider.pendingDeposits, hasLength(200));
    });
  });

  test('un fond est reconnu à son motif, comme dans l\'API', () {
    expect(depositTypeFromString(null, reasons: 'Fond Mai 2026'),
        DepositType.FOND);
    expect(depositTypeFromString(null, reasons: 'Cotisation Mai 2026'),
        DepositType.COTISATION);
    expect(depositTypeFromString('COTISATION', reasons: 'Fond'),
        DepositType.COTISATION);
  });

  test('les centimes s\'affichent seulement s\'il y en a', () {
    String shown(double amount) =>
        CurrencyUtils.formatAmountForCard(amount, Currency.EUR)
            .replaceAll(RegExp(r'\s'), ' ');
    expect(shown(3475.24), contains('3 475,24'));
    expect(shown(100), isNot(contains(',')));
  });

  group('par mois', () {
    final december = _deposits(1, 2, date: DateTime(2026, 12, 5));
    final november = _deposits(3, 1, date: DateTime(2026, 11, 5));

    test('le total ignore ce qui n\'est pas validé', () {
      final months = groupByMonth([
        ...december,
        makeDeposit(
            id: 9,
            creationDate: DateTime(2026, 12, 1),
            status: StatusDeposit.PENDING),
        ...november,
      ], complete: true);
      expect(months.map((m) => monthLabel(m.month)),
          ['Décembre 2026', 'Novembre 2026']);
      expect(months.map((m) => m.total), [200, 100]);
    });

    test('pas de total tant que le mois peut être incomplet', () {
      final months = groupByMonth([...december, ...november], complete: false);
      expect(months.map((m) => m.total), [200, null]);
    });

    test('le tri par motif garde des totaux exacts', () {
      final fine = makeDeposit(
          id: 8,
          amount: 5,
          reasons: 'SANCTION',
          creationDate: DateTime(2026, 12, 4));
      final months = groupByMonth([...december, fine, ...november],
          complete: false,
          keep: (d) => depositKindOf(d) == DepositKind.penalty);
      expect(months.single.total, 5);
    });
  });

  group('écran', () {
    late _FakeService service;

    Future<void> open(WidgetTester tester,
        {Size size = const Size(900, 3200)}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<TontineProvider>(
              create: (_) => _FakeProvider(service)),
          ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ],
        child: const MaterialApp(home: CashflowView()),
      ));
      await tester.pumpAndSettle();
    }

    setUp(() => service = _FakeService());

    testWidgets('mois, centimes du solde et bouton « Voir plus »',
        (tester) async {
      service.answer = (call) => call.status == 'PENDING'
          ? _page(const [])
          : call.page == 1
              ? _page(_deposits(1, 5, date: DateTime(2026, 12, 5)),
                  total: 6, hasMore: true)
              : _page(_deposits(6, 1, date: DateTime(2026, 11, 5)),
                  page: 2, total: 6);
      await open(tester);

      expect(find.textContaining('475,24'), findsOneWidget);
      expect(find.text('Décembre 2026'), findsOneWidget);
      expect(find.text('Novembre 2026'), findsNothing);

      await tester.tap(find.text('Voir plus'));
      await tester.pumpAndSettle();
      expect(find.text('Novembre 2026'), findsOneWidget);
      expect(find.text('Voir plus'), findsNothing);
    });

    testWidgets('« Réessayer » après un échec', (tester) async {
      service.answer = (_) => throw Exception('500');
      await open(tester);
      expect(find.text('Aucun mouvement trouvé'), findsNothing);

      service.answer = (call) =>
          _page(call.status == 'PENDING' ? const [] : _deposits(1, 1));
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Membre1'), findsOneWidget);
    });

    testWidgets('« Vérifier » ouvre tous les versements en attente',
        (tester) async {
      service.answer = (call) =>
          _page(call.status == 'PENDING' ? _deposits(1, 5) : const []);
      await open(tester);
      expect(find.text('5 versements à valider'), findsOneWidget);

      await tester.tap(find.text('Vérifier'));
      await tester.pumpAndSettle();
      expect(find.text('Valider'), findsNWidgets(5));
      expect(find.text('Rejeter'), findsNWidgets(5));
    });

    testWidgets('le tri charge la suite jusqu\'à trouver', (tester) async {
      service.answer = (call) => call.status == 'PENDING'
          ? _page(const [])
          : call.page == 1
              ? _page(_deposits(1, 100, date: DateTime(2026, 12, 5)),
                  total: 101, hasMore: true)
              : _page([
                  makeDeposit(
                      id: 500,
                      reasons: 'SANCTION',
                      author: makeMember(firstname: 'Tardif')),
                ], page: 2, total: 101);
      await open(tester);
      await tester.tap(find.text('Sanctions'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tardif'), findsOneWidget);
      expect(find.textContaining('Membre1 '), findsNothing);
    });

    testWidgets('les parts ont leur onglet', (tester) async {
      service.answer = (call) =>
          _page(call.status == 'PENDING' ? const [] : _deposits(1, 3));
      await open(tester, size: const Size(320, 640));
      expect(find.textContaining('Membre1').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Parts par membre'));
      await tester.pump();
      expect(find.textContaining('Membre1'), findsNothing);
    });
  });
}
