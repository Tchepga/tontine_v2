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
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/casflow/cashflow_view.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';
import 'package:tontine_v2/src/utils/currency_utils.dart';
import 'package:tontine_v2/src/utils/deposit_grouping.dart';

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

    test('le type est envoyé à l\'API, aussi pour la suite', () async {
      service.answer = (call) => _page(_deposits(call.page * 100, 20),
          page: call.page, total: 40, hasMore: call.page == 1);
      await provider.setDepositsType(1, DepositType.FOND);
      await provider.loadMoreDeposits(1);

      expect(service.calls.map((c) => c.type),
          [DepositType.FOND, DepositType.FOND]);
      expect(provider.deposits, hasLength(40));
      expect(provider.totalDeposits, 40);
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

    test('le graphique ne demande que les versements validés', () async {
      await provider.loadDepositsForYear(1, 2026);
      expect(service.calls.single.status, 'VALIDATED');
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

  test('un titre par mois', () {
    final rows = withMonthHeaders([
      ..._deposits(1, 2, date: DateTime(2026, 12, 5)),
      ..._deposits(3, 1, date: DateTime(2026, 11, 5)),
    ]);
    expect(rows.whereType<String>(), ['Décembre 2026', 'Novembre 2026']);
    expect(rows, hasLength(5));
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

    testWidgets('tous les versements en attente sont accessibles',
        (tester) async {
      service.answer = (call) => _page(
          call.status == 'PENDING' ? _deposits(1, 5) : const []);
      await open(tester);
      expect(find.byTooltip('Valider'), findsNWidgets(3));

      await tester.tap(find.text('Voir les 2 autres en attente'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Valider'), findsNWidgets(5));
    });

    testWidgets('les versements passent avant les parts par membre',
        (tester) async {
      service.answer = (call) =>
          _page(call.status == 'PENDING' ? const [] : _deposits(1, 3));
      await open(tester, size: const Size(320, 640));

      expect(find.text('Parts par membre'), findsNothing);
      expect(find.text('Mouvements (3)').hitTestable(), findsOneWidget);

      await tester.tap(find.text('Voir les parts par membre'));
      await tester.pumpAndSettle();
      expect(find.text('Parts par membre'), findsOneWidget);
    });
  });
}
