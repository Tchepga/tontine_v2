import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/models/closure_summary.dart';
import 'package:tontine_v2/src/providers/models/enum/currency.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/tontine_status.dart';
import 'package:tontine_v2/src/providers/models/member.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/rapport/rapport_view.dart';
import 'package:tontine_v2/src/screen/tontine/setting_tontine_view.dart';

import 'helpers/fixtures.dart';

final _me = makeMember(id: 1, roles: [Role.PRESIDENT]);

class _Auth extends AuthProvider {
  @override
  Member? get currentUser => _me;
}

/// Le serveur répond après la fin de l'animation du dialogue, comme en vrai.
class _Tontines extends TontineProvider {
  Object? error;
  Tontine current = makeTontine(title: 'Amis', members: [_me]);
  @override
  Tontine? get currentTontine => current;
  @override
  List<Role> rolesInCurrentTontine(int? memberId) => [Role.PRESIDENT];
  @override
  Future<void> loadTontines() async {}
  @override
  Future<Tontine> closeTontine(int tontineId) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (error != null) throw error!;
    current = Tontine(
      id: current.id,
      title: current.title,
      members: current.members,
      config: current.config,
      cashFlow: current.cashFlow,
      status: TontineStatus.CLOSED,
    );
    notifyListeners();
    return current;
  }

  @override
  Future<void> deactivateTontine(int tontineId) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    throw Exception('refus');
  }

  @override
  Future<ClosureSummary> getClosureSummary(int tontineId) async =>
      ClosureSummary(remainingBalance: 900, currency: Currency.EUR);
}

void main() {
  setUpAll(() => dotenv.loadFromString(envString: 'API_URL=http://localhost'));

  Future<_Tontines> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tontines = _Tontines();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth()),
        ChangeNotifierProvider<TontineProvider>.value(value: tontines),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => LoanProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        home: const SettingTontineView(),
        routes: {
          RapportView.routeName: (_) => const Scaffold(body: Text('RAPPORTS')),
        },
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    return tontines;
  }

  /// Image par image, pour que les dialogues aient le temps de se fermer.
  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(OutlinedButton, 'Clôturer la tontine'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clôturer'));
    await wait(tester, 1);
    expect(find.byType(AlertDialog), findsOneWidget);
    await wait(tester, 2);
  }

  testWidgets('la clôture se termine et mène au rapport', (tester) async {
    await open(tester);
    await confirm(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining('rapport de clôture est dans'), findsOneWidget);
    await tester.tap(find.text('Ouvrir les rapports'));
    await tester.pumpAndSettle();
    expect(find.text('RAPPORTS'), findsOneWidget);
  });

  testWidgets('une erreur de clôture est affichée', (tester) async {
    (await open(tester)).error = Exception('refus');
    await confirm(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('refus'), findsOneWidget);
  });

  testWidgets('une désactivation refusée ne bloque pas l’écran',
      (tester) async {
    await open(tester);
    await tester
        .tap(find.widgetWithText(ElevatedButton, 'Désactiver la tontine'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Désactiver'));
    await wait(tester, 3);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
