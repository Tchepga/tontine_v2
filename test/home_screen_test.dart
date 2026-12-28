import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/localization/l10n.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/deposit.dart';
import 'package:tontine_v2/src/providers/models/enum/available_language.dart';
import 'package:tontine_v2/src/providers/models/enum/deposit_type.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/status_deposit.dart';
import 'package:tontine_v2/src/providers/models/enum/type_notification.dart';
import 'package:tontine_v2/src/providers/models/event.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/member_contribution.dart';
import 'package:tontine_v2/src/providers/models/notification_tontine.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/casflow/cashflow_view.dart';
import 'package:tontine_v2/src/screen/dashboard_view.dart';
import 'package:tontine_v2/src/screen/event/event_view.dart';
import 'package:tontine_v2/src/screen/member/account_view.dart';
import 'package:tontine_v2/src/screen/member/member_view.dart';
import 'package:tontine_v2/src/screen/rapport/rapport_view.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';
import 'package:tontine_v2/src/screen/tontine/setting_tontine_view.dart';
import 'package:tontine_v2/src/theme/app_theme.dart';
import 'package:tontine_v2/src/widgets/menu_widget.dart';

import 'helpers/fixtures.dart';

/// Les écrans lisent l'heure réelle : les données suivent le mois en cours.
final _now = DateTime.now();
DateTime _day(int monthOffset, int day) =>
    DateTime.utc(_now.year, _now.month + monthOffset, day);

final _members = [
  makeMember(id: 1, firstname: 'Awa', lastname: 'Ndiaye'),
  makeMember(id: 2, firstname: 'Clarisse', lastname: 'Mbarga'),
  makeMember(id: 3, firstname: 'Ibrahim', lastname: 'Koné'),
  makeMember(id: 4, firstname: 'Moussa', lastname: 'Traoré'),
  makeMember(id: 5, firstname: 'Nadia', lastname: 'Fotso'),
  makeMember(id: 6, firstname: 'Serge', lastname: 'Kamga'),
];

class _Auth extends AuthProvider {
  final int id;
  _Auth(this.id);
  @override
  Member? get currentUser => _members[id - 1];
  @override
  Future<Member?> getCurrentUser() async => currentUser;
}

class _Events extends EventProvider {
  final bool store;
  _Events({this.store = false});
  @override
  List<Event> get events => [
    if (store)
      Event.fromJson({
        ...eventJson(title: l10n.meeting),
        'description': '',
        'startDate': DateTime.utc(
          _now.year,
          _now.month,
          _now.day,
          18,
          30,
        ).toIso8601String(),
        'endDate': null,
      }),
    Event.fromJson({
      ...eventJson(title: store ? l10n.meeting : 'Réunion'),
      'startDate': _day(1, 9).toIso8601String(),
      'endDate': null,
    }),
  ];
  @override
  Future<void> loadEvents(int tontineId) async {}
}

class _Notifications extends NotificationProvider {
  final int count;
  _Notifications(this.count);
  @override
  List<NotificationTontine> get notifications => [
    for (var i = 0; i < count; i++)
      NotificationTontine(
        id: i,
        message: '',
        type: TypeNotification.values.first,
        createdAt: _now,
        isRead: false,
        target: null,
        tontineId: 1,
      ),
  ];
  @override
  void startChecking(int tontineId) {}
}

class _Service extends TontineService {
  final List<Deposit> deposits;
  final bool store;
  bool fail = false;
  _Service(this.deposits, {this.store = false});

  @override
  Future<Tontine?> getTontine(int id) async => null;

  @override
  Future<PaginatedDeposits> getDeposits(
    int tontineId, {
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
    DepositType? type,
  }) async {
    if (fail) throw Exception('500');
    final items = status == 'PENDING'
        ? deposits.where((d) => d.status == StatusDeposit.PENDING).toList()
        : deposits;
    return PaginatedDeposits(
      items: items,
      total: items.length,
      page: 1,
      limit: limit,
      hasMore: false,
      fundTotal: store ? 280 : 0,
    );
  }

  @override
  Future<List<MemberContribution>> getMembersContributions(int id) async => [
    for (final m in _members)
      MemberContribution(
        memberId: m.id!,
        firstname: m.firstname!,
        lastname: m.lastname!,
        username: '',
        totalApproved: store
            ? (m.id! > 4 ? 440 : 550)
            : (m.id! > 4 ? 400 : 500),
        totalPending: m.id == 5 ? (store ? 110 : 100) : 0,
        totalRejected: 0,
        depositCount: 5,
        sharePercent: m.id! > 4 ? 14.29 : 17.86,
        shareAmount: store
            ? (m.id! > 4 ? 97.14 : 121.43)
            : (m.id! > 4 ? 400 : 500),
      ),
  ];
}

/// Bureau des captures.
const _office = {
  2: Role.VICE_PRESIDENT,
  3: Role.ACCOUNT_MANAGER,
  4: Role.OFFICE_MANAGER,
  6: Role.SECRETARY,
};

class _Tontines extends TontineProvider {
  final List<Role> roles;
  final bool store;
  _Tontines(_Service service, this.roles)
    : store = service.store,
      super(tontineService: service);

  @override
  List<Role> rolesInCurrentTontine(int? memberId) => memberId == 1
      ? roles
      : [store ? _office[memberId] ?? Role.TONTINARD : Role.TONTINARD];

  @override
  late final Tontine currentTontine = makeTontine(
    title: 'Tontine des Amis',
    cashAmount: store ? 680 : 2800,
    contributionPerShare: store ? 100 : null,
    fundEnabled: store ? true : null,
    fundPerShare: store ? 10 : null,
    members: [
      for (final m in _members)
        m.id == 1
            ? makeMember(
                id: 1,
                firstname: 'Awa',
                lastname: 'Ndiaye',
                roles: roles,
              )
            : makeMember(
                id: m.id!,
                firstname: m.firstname,
                lastname: m.lastname,
                roles: [
                  store ? _office[m.id] ?? Role.TONTINARD : Role.TONTINARD,
                ],
              ),
    ],
    parts: [
      for (final (i, id)
          in (store ? [1, 2, 3, 4, 5, 6] : [5, 6, 1, 2, 3, 4]).indexed)
        makePartOrder(
          id: i + 1,
          order: i + 1,
          member: _members[id - 1],
          period: _day(store ? i - 4 : i, _now.day),
        ),
    ],
  );
}

/// Tout le monde a versé le mois passé. Ce mois-ci : [paid], et Nadia attend.
List<Deposit> _deposits(List<int> paid) => [
  for (final (i, id) in paid.indexed)
    makeDeposit(
      id: 100 + i,
      author: _members[id - 1],
      reasons: 'VERSEMENT',
      creationDate: _day(0, 1),
    ),
  makeDeposit(
    id: 99,
    author: _members[4],
    reasons: 'VERSEMENT',
    status: StatusDeposit.PENDING,
    creationDate: _day(0, 1),
  ),
  for (final m in _members)
    makeDeposit(
      id: m.id!,
      author: m,
      reasons: 'VERSEMENT',
      creationDate: _day(-1, 5),
    ),
];

/// Données fictives des captures : cinq mois à 100 € et 10 € de fonds.
List<Deposit> _storeDeposits() {
  var id = 200;
  Deposit pay(
    int member,
    int month, {
    StatusDeposit status = StatusDeposit.VALIDATED,
  }) => makeDeposit(
    id: id--,
    author: _members[member - 1],
    amount: 110,
    fundAmount: 10,
    reasons: 'VERSEMENT',
    status: status,
    creationDate: _day(month, 5),
  );
  return [
    pay(5, 0, status: StatusDeposit.PENDING),
    for (var m = 4; m > 0; m--) pay(m, 0),
    for (var month = -1; month >= -4; month--)
      for (var m = 6; m > 0; m--) pay(m, month),
  ];
}

/// Les textes sans police utilisent celle des tests, faite de rectangles.
void _useFont(RenderObject object, String font) {
  if (object is RenderParagraph) {
    final text = object.text;
    if (text is TextSpan && text.style?.fontFamily == null) {
      object.text = TextSpan(
        text: text.text,
        children: text.children,
        style: (text.style ?? const TextStyle()).copyWith(fontFamily: font),
      );
    }
  }
  object.visitChildren((child) => _useFont(child, font));
}

/// Heure et icônes de la barre d'état, absentes d'un rendu de test.
class _StatusBar extends StatelessWidget {
  final double height;
  final double side;
  final String font;
  const _StatusBar({
    required this.height,
    required this.side,
    required this.font,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: EdgeInsets.symmetric(horizontal: side),
    alignment: Alignment.center,
    child: DefaultTextStyle(
      style: TextStyle(
        fontFamily: font,
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      child: const Row(
        children: [
          Text('9:41'),
          Spacer(),
          Icon(Icons.signal_cellular_alt, color: Colors.white, size: 18),
          SizedBox(width: 5),
          Icon(Icons.wifi, color: Colors.white, size: 18),
          SizedBox(width: 5),
          Icon(Icons.battery_full, color: Colors.white, size: 18),
        ],
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final captureDir = Platform.environment['CAPTURE_DIR'];

  setUpAll(() async {
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => '.dart_tool',
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (_) async => null,
        );
    final fonts = Platform.environment['FONT_DIR'];
    if (fonts == null) return;
    for (final (family, files) in [
      ('FlutterTest', ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold']),
      ('CupertinoSystemText', ['SFNS']),
      ('CupertinoSystemDisplay', ['SFNS']),
      ('Roboto', ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold']),
      ('MaterialIcons', ['MaterialIcons-Regular']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final ext = family == 'MaterialIcons' ? 'otf' : 'ttf';
        final path = file == 'SFNS'
            ? '/System/Library/Fonts/SFNS.ttf'
            : '$fonts/$file.$ext';
        if (!File(path).existsSync()) continue;
        loader.addFont(
          File(path).readAsBytes().then((b) => ByteData.sublistView(b)),
        );
      }
      await loader.load();
    }
  });
  tearDown(() => AppLanguage.current.value = AvailableLanguage.fr);

  Future<void> Function(String name) save = (_) async {};

  Future<_Service> open(
    WidgetTester tester,
    Widget screen, {
    List<int> paid = const [1, 2, 3, 4],
    List<Role> roles = const [Role.PRESIDENT],
    Size size = const Size(412, 915),
    double textScale = 1,
    bool fail = false,
    String? capture,
    bool store = false,
    double ratio = 2,
    double top = 0,
    double bottom = 0,
    double side = 24,
    String route = DashboardView.routeName,
  }) async {
    tester.view.physicalSize = size * ratio;
    tester.view.devicePixelRatio = ratio;
    tester.view.padding = FakeViewPadding(
      top: top * ratio,
      bottom: bottom * ratio,
    );
    tester.view.viewPadding = tester.view.padding;
    addTearDown(tester.view.reset);
    final service = _Service(
      store ? _storeDeposits() : _deposits(paid),
      store: store,
    )..fail = fail;
    final key = GlobalKey();
    final font = defaultTargetPlatform == TargetPlatform.iOS
        ? 'CupertinoSystemText'
        : 'Roboto';
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth(1)),
          ChangeNotifierProvider<TontineProvider>(
            create: (_) => _Tontines(service, roles),
          ),
          ChangeNotifierProvider<EventProvider>(
            create: (_) => _Events(store: store),
          ),
          ChangeNotifierProvider(create: (_) => LoanProvider()),
          ChangeNotifierProvider<NotificationProvider>(
            create: (_) => _Notifications(store ? 2 : 10),
          ),
        ],
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            locale: AppLanguage.locale,
            supportedLocales: AppLanguage.locales.values,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: store
                  ? Stack(
                      children: [
                        child!,
                        _StatusBar(height: top, side: side, font: font),
                      ],
                    )
                  : child!,
            ),
            onGenerateRoute: (_) => MaterialPageRoute(
              settings: RouteSettings(name: route),
              builder: (_) => screen,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    // Images pour comparer à la maquette : CAPTURE_DIR et FONT_DIR.
    save = (name) async {
      final directory = store ? Platform.environment['STORE_DIR'] : captureDir;
      if (directory == null) return;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: ratio);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$directory/$name.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
      });
    };
    if (capture != null) await save(capture);
    return service;
  }

  testWidgets('accueil : payée, groupe, pot et événement', (tester) async {
    await open(tester, const DashboardView(), capture: 'accueil-fr');
    expect(find.text('Payée'), findsOneWidget);
    expect(find.text('Déclarer mon versement'), findsNothing);
    expect(find.text('4 à jour sur 6'), findsOneWidget);
    expect(find.text('En attente : Serge Kamga'), findsOneWidget);
    expect(find.text('À valider : Nadia Fotso'), findsOneWidget);
    expect(find.textContaining('Reçoit le pot le'), findsOneWidget);
    expect(find.textContaining('600'), findsNWidgets(2));
    expect(find.textContaining('Réunion, '), findsOneWidget);
    expect(find.text('Accès rapide'), findsNothing);
    expect(find.byTooltip('Retour'), findsNothing);
  });

  testWidgets('accueil : cotisation à payer', (tester) async {
    await open(
      tester,
      const DashboardView(),
      paid: [2, 3, 4],
      capture: 'accueil-a-payer-fr',
    );
    expect(find.text('À payer'), findsOneWidget);
    expect(find.text('Déclarer mon versement'), findsOneWidget);
    expect(find.text('En attente : vous, Serge Kamga'), findsOneWidget);
  });

  testWidgets('accueil : un simple membre ne voit pas les noms', (
    tester,
  ) async {
    await open(tester, const DashboardView(), roles: [Role.TONTINARD]);
    expect(find.text('En attente : 1'), findsOneWidget);
    expect(find.text('À valider : 1'), findsOneWidget);
  });

  testWidgets('accueil : « Réessayer » après un échec', (tester) async {
    final service = await open(tester, const DashboardView(), fail: true);
    expect(find.text('4 à jour sur 6'), findsNothing);
    service.fail = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('4 à jour sur 6'), findsOneWidget);
  });

  testWidgets('« Voir tout » montre tout l\'ordre', (tester) async {
    await open(tester, const DashboardView());
    await tester.ensureVisible(find.text('Voir tout'));
    await tester.tap(find.text('Voir tout'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Moussa Traoré'), findsOneWidget);
  });

  testWidgets('trésorerie : deux onglets pour le bureau', (tester) async {
    await open(tester, const CashflowView(), capture: 'tresorerie-fr');
    expect(find.text('1 versement à valider'), findsOneWidget);
    expect(
      find.text('Nadia Fotso, 100 €'.replaceAll(' €', '\u00a0€')),
      findsOneWidget,
    );
    await tester.tap(find.text('Parts par membre'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('17,9'), findsNWidgets(4));
    await save('parts-fr');
  });

  testWidgets('trésorerie : un simple membre n\'a ni parts ni validation', (
    tester,
  ) async {
    await open(tester, const CashflowView(), roles: [Role.TONTINARD]);
    expect(find.text('Parts par membre'), findsNothing);
    expect(find.text('Vérifier'), findsNothing);
    expect(find.text('Versement'), findsOneWidget);
  });

  testWidgets('les réglages sont dans Compte, pour le bureau', (tester) async {
    await open(
      tester,
      const AccountView(),
      size: const Size(412, 2400),
      capture: 'compte-fr',
    );
    expect(find.text('Paramètres de la tontine'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      const AccountView(),
      size: const Size(412, 2400),
      roles: [Role.TONTINARD],
    );
    expect(find.text('Paramètres de la tontine'), findsNothing);
  });

  testWidgets('la barre du bas garde l\'accueil dessous', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/dashboard',
        onGenerateInitialRoutes: (name) => [
          MaterialPageRoute(
            settings: RouteSettings(name: name),
            builder: (_) => const Scaffold(
              body: Text('page accueil'),
              bottomNavigationBar: MenuWidget(),
            ),
          ),
        ],
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            body: Text('page ${settings.name}'),
            bottomNavigationBar: const MenuWidget(),
          ),
        ),
      ),
    );
    for (final tab in ['Trésorerie', 'Membres', 'Compte']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    expect(find.text('page /account'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('page accueil'), findsOneWidget);
  });

  // Un débordement fait échouer le test.
  for (final (name, size, scale) in [
    ('petit téléphone', const Size(320, 568), 1.0),
    ('grand texte', const Size(360, 740), 2.0),
    ('iPad', const Size(1024, 1366), 1.0),
  ]) {
    for (final language in AvailableLanguage.values) {
      final screens = <String, Widget>{
        'accueil': const DashboardView(),
        'tresorerie': const CashflowView(),
        'evenements': const EventView(),
      };
      screens.forEach((screenName, screen) {
        testWidgets('$screenName tient : $name, ${language.name}', (
          tester,
        ) async {
          AppLanguage.current.value = language;
          await open(
            tester,
            screen,
            paid: [2, 3, 4],
            size: size,
            textScale: scale,
            capture:
                '$screenName-${name.replaceAll(' ', '-')}-${language.name}',
          );
          // Le bas de la page aussi : hors écran, rien n'est dessiné.
          if (screenName == 'evenements') {
            await tester.drag(
              find.byType(ListView).first,
              const Offset(0, -2000),
            );
            await tester.pump(const Duration(seconds: 1));
            expect(find.text(l10n.addAnEvent).hitTestable(), findsOneWidget);
            await save(
              'evenements-bas-${name.replaceAll(' ', '-')}-${language.name}',
            );
          }
          expect(tester.takeException(), isNull);
        });
      });
    }
  }

  if (captureDir != null) {
    final all = <String, Widget>{
      'accueil-en': const DashboardView(),
      'tresorerie-en': const CashflowView(),
      'membres-en': const MemberView(),
      'evenements-en': const EventView(),
      'rapports-en': const RapportView(),
      'reglages-en': const SettingTontineView(),
    };
    all.forEach(
      (name, screen) => testWidgets('image $name', (tester) async {
        AppLanguage.current.value = AvailableLanguage.en;
        await open(tester, screen, capture: name);
      }),
    );
  }

  // Captures des stores, hors des tests habituels : STORE_DIR et FONT_DIR.
  final storeDir = Platform.environment['STORE_DIR'];
  if (storeDir == null) return;
  const devices = [
    // Dossier, taille, densité, haut, bas, côté de la barre d'état, iOS.
    ('iphone', Size(440, 956), 3.0, 62.0, 34.0, 48.0, true),
    ('iphone-moyen', Size(402, 874), 3.0, 62.0, 34.0, 44.0, true),
    ('ipad', Size(1032, 1376), 2.0, 32.0, 20.0, 24.0, true),
    ('android', Size(411.43, 731.43), 2.625, 24.0, 0.0, 16.0, false),
  ];
  const storeScreens = <String, (Widget, String)>{
    '1-accueil': (DashboardView(), DashboardView.routeName),
    '2-tresorerie': (CashflowView(), CashflowView.routeName),
    '3-parts': (CashflowView(), CashflowView.routeName),
    '4-membres': (MemberView(), MemberView.routeName),
    '5-evenements': (EventView(), EventView.routeName),
    '6-reglages': (SettingTontineView(), SettingTontineView.routeName),
  };
  for (final (device, size, ratio, top, bottom, side, ios) in devices) {
    for (final language in AvailableLanguage.values) {
      storeScreens.forEach((name, view) {
        testWidgets('store $device ${language.name} $name', (tester) async {
          debugDefaultTargetPlatformOverride = ios
              ? TargetPlatform.iOS
              : TargetPlatform.android;
          debugDisableShadows = false;
          AppLanguage.current.value = language;
          await open(
            tester,
            view.$1,
            store: true,
            route: view.$2,
            size: size,
            ratio: ratio,
            top: top,
            bottom: bottom,
            side: side,
          );
          if (name == '3-parts') {
            await tester.tap(find.text(l10n.sharesByMember));
            await tester.pump(const Duration(seconds: 1));
          }
          if (name == '6-reglages') {
            final card = find.text(l10n.contributionAndFundTitle);
            await tester.scrollUntilVisible(
              card,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            Scrollable.ensureVisible(
              tester.element(
                card,
              ), // Sur iPad, en bas : la suppression de la tontine reste hors écran.
              alignment: device == 'ipad' ? 0.72 : 0.04,
            );
            await tester.pump(const Duration(seconds: 1));
          }
          _useFont(
            tester.renderObject(find.byType(MaterialApp)),
            ios ? 'CupertinoSystemText' : 'Roboto',
          );
          await tester.pump();
          Directory(
            '$storeDir/$device/${language.name}',
          ).createSync(recursive: true);
          await save('$device/${language.name}/$name');
          debugDefaultTargetPlatformOverride = null;
          debugDisableShadows = true;
          expect(tester.takeException(), isNull);
        });
      });
    }
  }
}
