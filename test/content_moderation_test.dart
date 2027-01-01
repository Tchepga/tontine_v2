import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/localization/l10n.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/enum/available_language.dart';
import 'package:tontine_v2/src/providers/models/event.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/rapport_meeting.dart';
import 'package:tontine_v2/src/providers/models/sanction.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/event/event_view.dart';
import 'package:tontine_v2/src/screen/member/privacy_section.dart';
import 'package:tontine_v2/src/screen/rapport/rapport_view.dart';
import 'package:tontine_v2/src/services/hidden_members.dart';
import 'package:tontine_v2/src/theme/app_theme.dart';
import 'package:tontine_v2/src/utils/support_mail.dart';

import 'helpers/fixtures.dart';

final _me = makeMember(id: 1, firstname: 'Awa', lastname: 'Ndiaye');
final _other = makeMember(id: 2, firstname: 'Serge', lastname: 'Kamga');

class _Auth extends AuthProvider {
  @override
  Member? get currentUser => _me;
}

class _Events extends EventProvider {
  @override
  late final List<Event> events = [
    for (final (id, title, author) in [
      (11, 'Ma réunion', _me),
      (12, 'Fête de Serge', _other),
    ])
      Event.fromJson({
        ...eventJson(id: id, title: title),
        'startDate': DateTime.now().toIso8601String(),
        'endDate': null,
        'author': author.toJson(),
      }),
  ];
  @override
  Future<void> loadEvents(int tontineId) async {}
}

class _Tontines extends TontineProvider {
  final _tontine = makeTontine(id: 7)
    ..rapports = [
      for (final (id, title, author) in [
        (21, 'Mon rapport', _me),
        (22, 'Rapport de Serge', _other),
      ])
        RapportMeeting(
          id: id,
          title: title,
          content: 'Texte long. ' * 200,
          author: author,
          createdAt: DateTime(2026, 12, 1),
        ),
    ];
  @override
  Tontine? get currentTontine => _tontine;
  @override
  Future<List<RapportMeeting>> getRapportsForTontine(int tontineId) async =>
      _tontine.rapports;
  @override
  Future<List<Sanction>> getSanctionsForTontine(int tontineId) async => [];
  @override
  Future<void> loadDepositsForYear(int tontineId, int year) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  String? copied;

  late Directory storage;
  setUpAll(() async {
    storage = Directory.systemTemp.createTempSync('thoua_test');
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => storage.path,
    );
    // Téléphone sans application de messagerie.
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (_) async => false,
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    await GetStorage.init();
  });
  tearDownAll(() => storage.deleteSync(recursive: true));
  setUp(() async {
    copied = null;
    await GetStorage().remove('hidden_members_1');
  });
  tearDown(() => AppLanguage.current.value = AvailableLanguage.fr);

  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth()),
          ChangeNotifierProvider<TontineProvider>(create: (_) => _Tontines()),
          ChangeNotifierProvider<EventProvider>(create: (_) => _Events()),
          ChangeNotifierProvider(create: (_) => LoanProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: AppLanguage.locale,
          supportedLocales: AppLanguage.locales.values,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  test('e-mail : adresse, accents et retours à la ligne', () {
    final uri = SupportMail.uri('Thoua : aide', 'Événement & co\nn° 1 + 2');
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'ptchepga@gmail.com');
    expect(uri.toString(), isNot(contains('+')));
    expect(uri.queryParameters['subject'], 'Thoua : aide');
    expect(uri.queryParameters['body'], 'Événement & co\nn° 1 + 2');
  });

  test('masquer : séparé par compte, jamais soi-même', () async {
    final hidden = HiddenMembers.instance;
    await hidden.hide(1, _other);
    expect(hidden.of(1), {2: 'Serge Kamga'});
    expect(hidden.of(2), isEmpty);
    expect(hidden.of(null), isEmpty);
    expect(hidden.canHide(1, _me), isFalse);
    expect(hidden.canHide(null, _other), isFalse);
    await hidden.show(1, 2);
    expect(hidden.of(1), isEmpty);
  });

  for (final (name, screen, title, type, id) in [
    ('événement', const EventView(), 'Fête de Serge', 'Événement', 12),
    (
      'rapport',
      const RapportView(),
      'Rapport de Serge',
      'Rapport de réunion',
      22,
    ),
  ]) {
    testWidgets('$name : signaler, sans messagerie', (tester) async {
      await open(tester, screen);
      await tap(tester, title);
      expect(find.text('Modifier'), findsNothing);
      await tap(tester, 'Signaler ce contenu');
      await tap(tester, 'Harcèlement');
      expect(find.textContaining('ptchepga@gmail.com'), findsOneWidget);
      await tap(tester, 'Copier le message');
      expect(copied, contains('ptchepga@gmail.com'));
      expect(copied, contains('Type : $type'));
      expect(copied, contains('Contenu n° $id'));
      expect(copied, contains('Tontine n° 7'));
      expect(copied, contains('Motif : Harcèlement'));
      expect(find.text('Message copié'), findsOneWidget);
    });

    testWidgets('$name : masquer le membre', (tester) async {
      await open(tester, screen);
      await tap(tester, title);
      await tap(tester, 'Masquer les contenus de ce membre');
      await tap(tester, 'Annuler');
      expect(HiddenMembers.instance.of(1), isEmpty);
      await tap(tester, 'Masquer les contenus de ce membre');
      await tap(tester, 'Masquer');
      expect(HiddenMembers.instance.of(1), {2: 'Serge Kamga'});
      expect(find.text(title), findsNothing);
      final mine = name == 'rapport' ? 'Mon rapport' : 'Ma réunion';
      expect(find.text(mine), findsOneWidget);
      // Ses propres contenus : signaler seulement.
      await tap(tester, mine);
      expect(find.text('Signaler ce contenu'), findsOneWidget);
      expect(find.text('Masquer les contenus de ce membre'), findsNothing);
    });

    for (final language in AvailableLanguage.values) {
      testWidgets('$name : détail en grand texte, ${language.name}', (
        tester,
      ) async {
        AppLanguage.current.value = language;
        await open(tester, screen, size: const Size(360, 740), textScale: 2);
        if (name == 'événement') {
          // Sous le calendrier, hors de l'écran.
          await tester.drag(
            find.byType(ListView).first,
            const Offset(0, -2000),
          );
          await tester.pumpAndSettle();
        }
        await tap(tester, title);
        await tap(tester, l10n.reportContent);
        expect(find.text(l10n.reasonOther), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('compte : réafficher un membre et écrire', (tester) async {
    await HiddenMembers.instance.hide(1, _other);
    await open(
      tester,
      const Scaffold(body: SingleChildScrollView(child: PrivacySection())),
    );
    await tap(tester, 'Membres masqués');
    expect(find.text('Serge Kamga'), findsOneWidget);
    await tap(tester, 'Afficher');
    expect(find.text("Vous n'avez masqué aucun membre."), findsOneWidget);
    expect(HiddenMembers.instance.of(1), isEmpty);
    await tap(tester, 'Fermer');
    await tap(tester, 'Aide et contact');
    expect(find.textContaining('ptchepga@gmail.com'), findsOneWidget);
  });
}
