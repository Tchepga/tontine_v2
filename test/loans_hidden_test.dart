import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/config/feature_flags.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/enum/currency.dart';
import 'package:tontine_v2/src/providers/models/enum/system_type.dart';
import 'package:tontine_v2/src/providers/models/cashflow.dart';
import 'package:tontine_v2/src/providers/models/sanction.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/features_explanation_view.dart';
import 'package:tontine_v2/src/screen/services/dto/tontine_dto.dart';
import 'package:tontine_v2/src/screen/tontine/select_tontine_view.dart';
import 'package:tontine_v2/src/screen/tontine/setting_tontine_view.dart';
import 'package:tontine_v2/src/widgets/menu_widget.dart';

import 'helpers/fixtures.dart';

class _FakeTontineProvider extends TontineProvider {
  CreateTontineDto? created;

  CreateConfigTontineDto? savedConfig;
  Tontine? current;

  @override
  Tontine? get currentTontine => current;

  @override
  Future<void> createTontine(CreateTontineDto tontine) async {
    created = tontine;
  }

  @override
  Future<void> updateTontineConfig(
      int tontineId, CreateConfigTontineDto configDto) async {
    savedConfig = configDto;
  }

  @override
  Future<void> loadTontines() async {}
}

class _FakeAuthProvider extends AuthProvider {
  @override
  Future<Member?> getCurrentUser() async => makeMember();
}

final _loanWords = RegExp('prêt|emprunt|taux', caseSensitive: false);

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

  test('les prêts sont désactivés pour la publication', () {
    expect(kLoansEnabled, isFalse);
    for (final role in Role.values) {
      expect(role.description, isNot(matches(_loanWords)));
    }
  });

  testWidgets('le menu mène au compte sans passer par les prêts',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => Scaffold(
          body: Text('page ${settings.name}'),
          bottomNavigationBar: const MenuWidget(),
        ),
      ),
    ));
    expect(find.textContaining(_loanWords), findsNothing);

    await tester.tap(find.text('Compte'));
    await tester.pumpAndSettle();
    expect(find.text('page /account'), findsOneWidget);
  });

  testWidgets("la présentation ne parle pas de prêt", (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FeaturesExplanationView()));
    while (find.text('Suivant').evaluate().isNotEmpty) {
      expect(find.textContaining(_loanWords), findsNothing);
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining(_loanWords), findsNothing);
    expect(find.text('Étape 4 / 4'), findsOneWidget);
  });

  testWidgets('créer une tontine envoie des valeurs de prêt valides',
      (tester) async {
    final tontines = _FakeTontineProvider();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<TontineProvider>.value(value: tontines),
        ChangeNotifierProvider<AuthProvider>(create: (_) => _FakeAuthProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MaterialApp(home: SelectTontineView()),
    ));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.textContaining(_loanWords), findsNothing);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nom de la tontine*'), 'Ma tontine');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre maximum de membres*'), '20');
    // Même action que le bouton du bas, ici caché par le message hors ligne.
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();

    final config = tontines.created!.toJson()['config'];
    expect(config['defaultLoanRate'], 2);
    expect(config['defaultLoanDuration'], 30);
    expect(config['minLoanAmount'], 100);
    expect(config['countMaxMember'], 20);
  });

  testWidgets('enregistrer les réglages conserve les valeurs masquées',
      (tester) async {
    final tontines = _FakeTontineProvider()
      ..current = Tontine(
        id: 1,
        title: 'Test',
        members: [makeMember()],
        config: ConfigTontine(
          id: 3,
          defaultLoanRate: 7,
          defaultLoanDuration: 45,
          minLoanAmount: 250,
          systemType: SystemType.AUCTION,
        ),
        cashFlow:
            CashFlow(id: 1, amount: 0, currency: Currency.EUR, dividendes: 0),
      );
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<TontineProvider>.value(value: tontines),
        ChangeNotifierProvider<AuthProvider>(create: (_) => _FakeAuthProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MaterialApp(home: SettingTontineView()),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining(_loanWords), findsNothing);
    expect(find.text('Activer le rappel fin de mois'), findsNothing);

    await tester.tap(find.text('Enregistrer les paramètres'));
    await tester.pumpAndSettle();

    final config = tontines.savedConfig!.toJson();
    expect(config['defaultLoanRate'], 7);
    expect(config['defaultLoanDuration'], 45);
    expect(config['minLoanAmount'], 250);
    expect(config['systemType'], 'AUCTION');
    expect(config.containsKey('rateMaps'), isFalse);
  });

  test("les taux entiers renvoyés par l'API sont lisibles", () {
    final rate = RateMap.fromJson(
        {'id': 1, 'minAmount': 0, 'maxAmount': 500, 'rate': 3});
    expect(rate.rate, 3.0);
  });

  test('une ancienne sanction sans membre reste lisible', () {
    final sanction = Sanction.fromJson({
      'id': 1,
      'type': 'WARNING',
      'description': 'Retard',
      'gulty': null,
    });
    expect(sanction.gulty.lastname, 'non renseigné');
  });
}
