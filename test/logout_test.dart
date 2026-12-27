import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontine_v2/src/providers/auth_provider.dart';
import 'package:tontine_v2/src/providers/event_provider.dart';
import 'package:tontine_v2/src/providers/loan_provider.dart';
import 'package:tontine_v2/src/providers/notification_provider.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/login_view.dart';
import 'package:tontine_v2/src/widgets/action_menu.dart';
import 'package:tontine_v2/src/widgets/logout_dialog.dart';

class _FakeAuth extends AuthProvider {
  int logouts = 0;
  @override
  Future<void> logout() async => logouts++;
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

  Future<_FakeAuth> open(WidgetTester tester) async {
    final auth = _FakeAuth();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider(create: (_) => TontineProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => LoanProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        routes: {LoginView.routeName: (_) => const Text('Page de connexion')},
        home: Builder(
          builder: (context) => Scaffold(
            appBar: const ActionMenu(title: 'Accueil'),
            body: TextButton(
              onPressed: () => confirmLogout(context),
              child: const Text('Quitter'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Quitter'));
    await tester.pumpAndSettle();
    return auth;
  }

  testWidgets('l\'en-tête n\'a plus de bouton de déconnexion', (tester) async {
    await open(tester);
    expect(find.byIcon(Icons.power_settings_new), findsNothing);
  });

  testWidgets('« Annuler » garde la session', (tester) async {
    final auth = await open(tester);
    expect(find.text('Se déconnecter ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(auth.logouts, 0);
    expect(find.text('Quitter'), findsOneWidget);
  });

  testWidgets('« Se déconnecter » ferme la session', (tester) async {
    final auth = await open(tester);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(auth.logouts, 1);
    expect(find.text('Page de connexion'), findsOneWidget);
  });
}
