import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/app.dart';
import 'package:tontine_v2/src/localization/l10n.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/enum/available_language.dart';
import 'package:tontine_v2/src/providers/models/enum/currency.dart';
import 'package:tontine_v2/src/providers/models/enum/deposit_reason.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/auth/register_view.dart';
import 'package:tontine_v2/src/screen/casflow/cashflow_view.dart';
import 'package:tontine_v2/src/screen/casflow/edit_mouvement.dart';
import 'package:tontine_v2/src/screen/dashboard_view.dart';
import 'package:tontine_v2/src/screen/event/event_view.dart';
import 'package:tontine_v2/src/screen/login_view.dart';
import 'package:tontine_v2/src/screen/member/account_view.dart';
import 'package:tontine_v2/src/screen/member/member_view.dart';
import 'package:tontine_v2/src/screen/rapport/rapport_view.dart';
import 'package:tontine_v2/src/screen/tontine/setting_tontine_view.dart';
import 'package:tontine_v2/src/settings/settings_controller.dart';
import 'package:tontine_v2/src/settings/settings_service.dart';
import 'package:tontine_v2/src/theme/app_theme.dart';
import 'package:tontine_v2/src/utils/currency_utils.dart';
import 'package:tontine_v2/src/utils/deposit_grouping.dart';

import 'helpers/fixtures.dart';

class _FakeAuth extends AuthProvider {
  @override
  Member? get currentUser => makeMember();
}

class _FakeProvider extends TontineProvider {
  @override
  Tontine? get currentTontine => makeTontine(cashAmount: 3475.24);
  @override
  List<Role> rolesInCurrentTontine(int? memberId) => [Role.PRESIDENT];
}

Map<String, dynamic> _arb(String language) =>
    jsonDecode(File('lib/src/localization/app_$language.arb')
        .readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

List<String> _placeholders(String text) =>
    RegExp(r'\{(\w+)[,}]').allMatches(text).map((m) => m[1]!).toSet().toList()
      ..sort();

Widget _app(Widget child) => MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => _FakeAuth()),
        ChangeNotifierProvider<TontineProvider>(create: (_) => _FakeProvider()),
        ChangeNotifierProvider(create: (_) => LoanProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: child,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '.dart_tool',
    );
    await GetStorage.init();
  });

  setUp(() => AppLanguage.current.value = AvailableLanguage.en);
  tearDown(() => AppLanguage.current.value = AvailableLanguage.fr);

  group('fichiers de traduction', () {
    final fr = _arb('fr'), en = _arb('en');

    test('les deux langues ont les mêmes clés, sans texte vide', () {
      expect(_keys(en), _keys(fr));
      for (final key in _keys(fr)) {
        expect((fr[key] as String).trim(), isNotEmpty, reason: key);
        expect((en[key] as String).trim(), isNotEmpty, reason: key);
      }
    });

    test('les valeurs insérées sont les mêmes dans les deux langues', () {
      for (final key in _keys(fr)) {
        expect(_placeholders(en[key] as String),
            _placeholders(fr[key] as String), reason: key);
      }
    });

    test('aucun texte anglais ne contient de mot français courant', () {
      final french = RegExp(
          r'\b(le|la|les|des|une|vous|votre|pour|avec|membre|versement)\b',
          caseSensitive: false);
      for (final key in _keys(en)) {
        expect(french.hasMatch(en[key] as String), isFalse,
            reason: '$key : ${en[key]}');
      }
    });
  });

  test('le français est la langue par défaut', () {
    GetStorage().remove('selected_language');
    AppLanguage.load();
    expect(AppLanguage.current.value, AvailableLanguage.fr);
    expect(formatDate(DateTime(2026, 12, 5)), '05/12/2026');
  });

  test('la langue choisie est gardée', () async {
    await AppLanguage.select(AvailableLanguage.en);
    AppLanguage.current.value = AvailableLanguage.fr;
    AppLanguage.load();
    expect(AppLanguage.current.value, AvailableLanguage.en);
    await GetStorage().remove('selected_language');
  });

  test('dates, montants, mois et pluriels en anglais', () {
    final date = DateTime(2026, 12, 5, 9, 30);
    expect(formatDate(date), '5 Dec 2026');
    expect(formatDateTime(date), '5 Dec 2026, 09:30');
    expect(monthLabel(date), 'December 2026');
    expect(CurrencyUtils.formatAmountForCard(3475.24, Currency.EUR),
        '€3,475.24');
    expect(l10n.paymentsSaved(1), '1 payment saved');
    expect(l10n.paymentsSaved(3), '3 payments saved');
  });

  test('les codes envoyés à l\'API ne sont pas traduits', () {
    expect(DepositReason.VERSEMENT.displayName, 'Contribution');
    expect(depositReasonToString(DepositReason.VERSEMENT), 'VERSEMENT');
  });

  final screens = <String, (Widget, String)>{
    'connexion': (const LoginView(), 'Sign in'),
    'inscription': (const RegisterView(), 'Create an account'),
    'accueil': (const DashboardView(), 'Reports and penalties'),
    'trésorerie': (const CashflowView(), 'Shares by member'),
    'versement': (const EditMouvement(), 'New payment'),
    'membres': (const MemberView(), 'Tontine committee'),
    'événements': (const EventView(), 'Calendar'),
    'rapports': (const RapportView(), 'Reports and penalties'),
    'compte': (const AccountView(), 'Language'),
    'paramètres': (const SettingTontineView(), 'Tontine settings'),
  };
  screens.forEach((name, screen) {
    testWidgets('écran en anglais : $name', (tester) async {
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(MaterialApp(
        theme: AppTheme.lightTheme,
        home: screen.$1,
      )));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(screen.$2), findsWidgets);

      final french = RegExp(
          r"[éèêàçù]|\b(le|la|les|des|une|vous|votre|pour)\b",
          caseSensitive: false);
      final left = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
          .where((t) => french.hasMatch(t) && t != 'Français');
      expect(left, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  testWidgets('changer de langue traduit la page déjà ouverte',
      (tester) async {
    AppLanguage.current.value = AvailableLanguage.fr;
    final settings = SettingsController(SettingsService());
    await settings.loadSettings();
    await tester.pumpWidget(_app(MyApp(settingsController: settings)));
    await tester.pump(const Duration(seconds: 1));
    // Sans API, l'app reste sur sa page d'erreur de connexion.
    expect(find.text('Problème de connexion ou service indisponible'),
        findsOneWidget);

    AppLanguage.current.value = AvailableLanguage.en;
    await tester.pump();
    expect(find.text('Connection problem or service unavailable'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  });
}
