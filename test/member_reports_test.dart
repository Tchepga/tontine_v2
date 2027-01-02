import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/member_report.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/member/member_view.dart';
import 'package:tontine_v2/src/screen/member/widgets/member_warning.dart';
import 'package:tontine_v2/src/screen/member/widgets/my_reports_section.dart';
import 'package:tontine_v2/src/screen/services/dto/member_report_dto.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';

import 'helpers/fixtures.dart';

final _awa = makeMember(id: 1, firstname: 'Awa', roles: [Role.PRESIDENT]);
final _ben = makeMember(id: 2, firstname: 'Ben', roles: [Role.SECRETARY]);
final _sam = makeMember(id: 3, firstname: 'Sam');

MemberReport _report(Member member,
        {bool excluded = false, String? contestation}) => MemberReport(
      id: 7,
      reason: ReportReason.UNPAID,
      excluded: excluded,
      contestation: contestation,
      createdAt: DateTime(2027, 1, 1),
      member: member,
      author: _awa,
    );

MyReport _mine(
        {bool contested = false,
        bool maintained = false,
        bool appealed = false}) => MyReport(
      id: 7,
      reason: ReportReason.LATE,
      description: 'Trois mois',
      createdAt: DateTime(2027, 1, 1),
      shareFrom: DateTime(2027, 1, 8),
      shareUntil: DateTime(2028, 1, 1),
      contested: contested,
      maintained: maintained,
      appealed: appealed,
      tontineTitle: 'Amicales',
    );

class _Auth extends AuthProvider {
  final Member me;
  _Auth(this.me);
  @override
  Member? get currentUser => me;
  @override
  Future<Member?> getCurrentUser() async => me;
}

class _Service extends TontineService {
  List<MemberReport>? reports = [];
  bool shared = false;
  MemberWarning warning = const MemberWarning();
  List<MyReport> mine = [];
  final calls = <Object>[];

  @override
  Future<MemberReports?> getMemberReports(int tontineId) async {
    calls.add('lecture');
    return reports == null ? null : (shared: shared, items: reports!);
  }

  @override
  Future<MemberWarning> getMemberWarning(int id, String name) async {
    calls.add(['avertir', name]);
    return warning;
  }

  @override
  Future<List<MyReport>> getMyReports() async => mine;
  @override
  Future<void> contestReport(int id, String message) async {
    calls.add(['contester', id, message]);
    mine = [_mine(contested: true)];
  }

  @override
  Future<void> appealReport(int id, String message) async {
    calls.add(['recours', id, message]);
    mine = [_mine(contested: true, maintained: true, appealed: true)];
  }

  @override
  Future<void> maintainMemberReport(int tontineId, int id) async =>
      calls.add(['maintenir', id]);

  @override
  Future<void> reportMember(int tontineId, int id, MemberReportDto dto) async =>
      calls.add(['signaler', id, dto.toJson()]);
  @override
  Future<void> excludeMember(
          int tontineId, int id, MemberReportDto dto) async =>
      calls.add(['exclure', id, dto.toJson()]);
  @override
  Future<void> removeMemberFromTontine(int tontineId, int id) async =>
      calls.add(['supprimer', id]);
  @override
  Future<void> withdrawMemberReport(int tontineId, int id) async {
    calls.add(['retirer', id]);
    reports = [];
  }
}

class _Tontines extends TontineProvider {
  _Tontines(_Service service) : super(tontineService: service);
  final _tontine = makeTontine(members: [_awa, _ben, _sam]);
  @override
  Tontine? get currentTontine => _tontine;
  @override
  List<Role> rolesInCurrentTontine(int? memberId) => _tontine.members
      .firstWhere((m) => m.id == memberId)
      .user!
      .roles!;
  @override
  Future<void> loadTontines() async {}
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

  Future<_Service> open(WidgetTester tester, Member me,
      {List<MemberReport>? reports = const [], bool shared = false}) async {
    // Large : la police des tests est bien plus large que la vraie.
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = _Service()
      ..reports = reports
      ..shared = shared;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth(me)),
        ChangeNotifierProvider<TontineProvider>(
            create: (_) => _Tontines(service)),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => LoanProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MaterialApp(home: MemberView()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(TabBar), matching: find.text('Membres')));
    await tester.pumpAndSettle();
    return service;
  }

  Future<void> choose(WidgetTester tester, String reason) async {
    await tester.tap(find.byType(DropdownButtonFormField<ReportReason>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(reason).last);
    await tester.pumpAndSettle();
  }

  testWidgets('un simple membre ne voit ni ne demande rien', (tester) async {
    final service = await open(tester, _sam, reports: [_report(_sam)]);
    expect(service.calls, isEmpty);
    expect(find.text('Signaler au bureau'), findsNothing);
    expect(find.text('1 signalement'), findsNothing);
    expect(find.byTooltip('Membres signalés'), findsNothing);
  });

  testWidgets('rien avec une ancienne API', (tester) async {
    await open(tester, _awa, reports: null);
    expect(find.text('Signaler au bureau'), findsNothing);
    await tester.tap(find.byIcon(Icons.delete_outline).last);
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNothing);
  });

  testWidgets('le secrétaire signale, pas lui-même', (tester) async {
    final service = await open(tester, _ben);
    expect(find.text('Signaler au bureau'), findsNWidgets(2));
    await tester.tap(find.text('Signaler au bureau').last);
    await tester.pumpAndSettle();
    final save = find.text('Enregistrer le signalement');
    await tester.tap(save);
    await tester.pump();
    expect(find.text('Choisissez un motif'), findsOneWidget);

    await choose(tester, 'Autre');
    await tester.tap(save);
    await tester.pump();
    expect(find.text('Expliquez le motif'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), ' Insultes ');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(service.calls, [
      'lecture',
      [
        'signaler',
        3,
        {'reason': 'OTHER', 'description': 'Insultes'}
      ],
      'lecture',
    ]);
    expect(find.text('Signalement enregistré'), findsOneWidget);
  });

  testWidgets('le bureau consulte et retire un signalement', (tester) async {
    final service = await open(tester, _ben, reports: [_report(_sam)]);
    await tester.tap(find.text('1 signalement'));
    await tester.pumpAndSettle();
    expect(find.text('Cotisation impayée'), findsOneWidget);
    expect(find.text('Signalé par Awa Martin, 01/01/2027'), findsOneWidget);
    await tester.tap(find.byTooltip('Retirer le signalement'));
    await tester.pumpAndSettle();
    await tester
        .tap(find.widgetWithText(FilledButton, 'Retirer le signalement'));
    await tester.pumpAndSettle();
    expect(service.calls, contains(equals(['retirer', 7])));
    expect(find.text('Aucun signalement en cours.'), findsOneWidget);
  });

  testWidgets('la liste garde les exclus, sans retrait pour soi',
      (tester) async {
    final gone = makeMember(id: 9, firstname: 'Zoé');
    await open(tester, _ben, reports: [_report(gone, excluded: true)]);
    await tester.tap(find.byTooltip('Membres signalés'));
    await tester.pumpAndSettle();
    expect(find.text('Zoé Martin : Cotisation impayée'), findsOneWidget);
    expect(find.textContaining('Exclu de la tontine'), findsOneWidget);

    await open(tester, _ben, reports: [_report(_ben)]);
    await tester.tap(find.byTooltip('Membres signalés'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer le signalement'), findsNothing);
  });

  testWidgets('exclure avec ou sans signalement', (tester) async {
    var service = await open(tester, _awa);
    await tester.tap(find.byIcon(Icons.delete_outline).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pump();
    expect(service.calls, ['lecture']);
    await choose(tester, 'Non-respect des règles');
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(
        service.calls,
        contains(equals([
          'exclure',
          3,
          {'reason': 'RULES'}
        ])));
    expect(find.byType(AlertDialog), findsNothing);

    service = await open(tester, _awa);
    await tester.tap(find.byIcon(Icons.delete_outline).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(service.calls, contains(equals(['supprimer', 3])));
  });

  Widget host(_Service service, Widget child) => MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth(_awa)),
          ChangeNotifierProvider<TontineProvider>(
              create: (_) => _Tontines(service)),
        ],
        child: MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: child))),
      );

  testWidgets('avertit avant d’ajouter un membre signalé', (tester) async {
    final service = _Service();
    final answers = <bool>[];
    await tester.pumpWidget(host(
      service,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              answers.add(await confirmReportedMember(context, _sam)),
          child: const Text('ajouter'),
        ),
      ),
    ));
    await tester.tap(find.text('ajouter'));
    await tester.pumpAndSettle();
    expect(answers, [true]);
    expect(service.calls, [
      ['avertir', 'alice']
    ]);

    service.warning = MemberWarning.fromJson(
        {'reports': 2, 'excluded': true, 'sanctioned': true});
    for (final (button, answer) in [
      ('Ne pas ajouter', false),
      ('Ajouter quand même', true),
    ]) {
      await tester.tap(find.text('ajouter'));
      await tester.pumpAndSettle();
      expect(find.text('Attention au profil de Sam Martin'), findsOneWidget);
      expect(
          find.text('2 signalements\nExclusion d’une tontine\n'
              'Sanction dans une tontine'),
          findsOneWidget);
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(answers.last, answer);
    }
  });

  testWidgets('dit quand le profil n’a pas pu être vérifié', (tester) async {
    final service = _Service()..warning = const MemberWarning(limited: true);
    await tester.pumpWidget(host(
      service,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => confirmReportedMember(context, _sam),
          child: const Text('ajouter'),
        ),
      ),
    ));
    await tester.tap(find.text('ajouter'));
    await tester.pumpAndSettle();
    expect(find.text('Profil non vérifié'), findsOneWidget);
    expect(find.textContaining('Attention au profil'), findsNothing);
  });

  testWidgets('la personne signalée lit et conteste', (tester) async {
    final service = _Service();
    await tester.pumpWidget(host(service, const MyReportsSection()));
    await tester.pumpAndSettle();
    expect(find.text('Signalements vous concernant'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    service.mine = [_mine()];
    await tester.pumpWidget(host(service, const MyReportsSection()));
    await tester.pumpAndSettle();
    expect(find.text('Amicales : Retards répétés'), findsOneWidget);
    expect(find.textContaining('du 08/01/2027 au 01/01/2028'), findsOneWidget);
    await tester.tap(find.text('Contester'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Envoyer'));
    await tester.pump();
    expect(service.calls, isEmpty);
    await tester.enterText(find.byType(TextField), ' Payé ');
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();
    expect(service.calls, [
      ['contester', 7, 'Payé']
    ]);
    expect(find.text('Contester'), findsNothing);
    expect(find.textContaining('ne sont plus averties'), findsOneWidget);
  });

  testWidgets('le bureau maintient un signalement contesté', (tester) async {
    final service = await open(tester, _ben,
        reports: [_report(_sam, contestation: 'Payé')], shared: true);
    await tester.tap(find.text('1 signalement'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Contesté : Payé'), findsOneWidget);
    expect(find.textContaining('Seuls les faits graves'), findsOneWidget);
    await tester.tap(find.text('Maintenir le signalement'));
    await tester.pumpAndSettle();
    expect(service.calls, contains(equals(['maintenir', 7])));

    // Awa a écrit ce signalement.
    await open(tester, _awa,
        reports: [_report(_sam, contestation: 'Payé')], shared: true);
    await tester.tap(find.text('1 signalement'));
    await tester.pumpAndSettle();
    expect(find.text('Maintenir le signalement'), findsNothing);
    expect(find.textContaining('Un autre membre du bureau'), findsOneWidget);
    expect(find.byTooltip('Retirer le signalement'), findsOneWidget);
  });

  testWidgets('annonce le partage pour un fait grave seulement',
      (tester) async {
    await open(tester, _ben, shared: true);
    await tester.tap(find.text('Signaler au bureau').last);
    await tester.pumpAndSettle();
    final shared = find.textContaining('avertissement montré aux présidents');
    await choose(tester, 'Retards répétés');
    expect(shared, findsNothing);
    await choose(tester, 'Cotisation impayée');
    expect(shared, findsOneWidget);
  });

  testWidgets('un signalement maintenu peut aller devant Thoua',
      (tester) async {
    final service = _Service()
      ..mine = [_mine(contested: true, maintained: true)];
    await tester.pumpWidget(host(service, const MyReportsSection()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demander à Thoua de trancher'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Payé');
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();
    expect(service.calls, [
      ['recours', 7, 'Payé']
    ]);
    expect(find.text('Demander à Thoua de trancher'), findsNothing);
    expect(find.textContaining('Thoua examine'), findsOneWidget);
  });

  test('lit la réponse de l’API', () {
    final report = MemberReport.fromJson({
      'id': 4,
      'reason': 'NOUVEAU',
      'description': null,
      'excluded': true,
      'createdAt': '2027-01-01T10:00:00.000Z',
      'member': {'id': 3, 'firstname': 'Sam', 'lastname': 'S'},
      'author': {'id': 1, 'firstname': 'Awa', 'lastname': 'A'},
    });
    expect(report.reason, ReportReason.OTHER);
    expect(report.excluded, isTrue);
    expect(report.member.firstname, 'Sam');
  });
}
