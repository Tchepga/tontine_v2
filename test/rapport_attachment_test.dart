import 'dart:io';

// ignore_for_file: depend_on_referenced_packages
import 'package:file_picker/file_picker.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_file_platform_interface/open_file_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/providers/tontine_provider.dart';
import 'package:tontine_v2/src/screen/rapport/widgets/rapport_attachment.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';

import 'helpers/fixtures.dart';

class _Tontines extends TontineProvider {
  final File file;
  bool offline = false;
  int downloads = 0;
  _Tontines(this.file);
  @override
  Tontine? get currentTontine => makeTontine(title: 'Amis');
  @override
  Future<File> downloadRapportAttachment(int tontineId, int rapportId) async {
    downloads++;
    if (offline) throw Exception('hors ligne');
    return file;
  }
}

class _Open extends OpenFilePlatform {
  final opened = <String?>[];
  ResultType type = ResultType.done;
  @override
  Future<OpenResult> open(String? filePath,
      {String? type,
      bool isIOSAppOpen = false,
      String linuxDesktopName = 'xdg',
      bool linuxUseGio = false,
      bool linuxByProcess = true}) async {
    opened.add(filePath);
    return OpenResult(type: this.type);
  }
}

class _Picker extends FilePickerPlatform {
  String? name;
  Uint8List? bytes;
  @override
  Future<Uri?> saveFile(
      {required String fileName,
      required Uint8List bytes,
      String mimeType = 'application/octet-stream',
      String? dialogTitle,
      String? initialDirectory,
      dynamic Function(FilePickerStatus)? onFileSaving,
      WindowsOptions windowsOptions = const WindowsOptions(),
      LinuxOptions linuxOptions = const LinuxOptions(),
      WebOptions webOptions = const WebOptions()}) async {
    name = fileName;
    this.bytes = bytes;
    return Uri.parse('content://telechargements/1');
  }
}

class _Share extends SharePlatform {
  final shared = <String>[];
  @override
  Future<ShareResult> share(ShareParams params) async {
    shared.addAll(params.files!.map((f) => f.path));
    return ShareResult.unavailable;
  }
}

void main() {
  late Directory dir;
  late _Tontines tontines;
  final opener = _Open();
  final picker = _Picker();
  final share = _Share();

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => dir.path);
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    OpenFilePlatform.platform = opener;
    FilePickerPlatform.instance = picker;
    SharePlatform.instance = share;
    dir = Directory.systemTemp.createTempSync('thoua_pj');
  });
  tearDownAll(() => dir.deleteSync(recursive: true));
  setUp(() {
    opener
      ..opened.clear()
      ..type = ResultType.done;
    tontines = _Tontines(
        File('${dir.path}/rapport-de-cloture.pdf')..writeAsBytesSync([1, 2]));
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider<TontineProvider>.value(
      value: tontines,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showRapportAttachment(context, 22),
            child: const Text('PJ'),
          ),
        ),
      ),
    ));
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    // Laisse finir les vraies lectures de fichier.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('se télécharge et s’ouvre autant de fois que voulu',
      (tester) async {
    await show(tester);
    for (var i = 1; i <= 3; i++) {
      await tap(tester, 'PJ');
      await tap(tester, 'Ouvrir');
      expect(tontines.downloads, i);
      expect(opener.opened, hasLength(i));
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Ouvrir'), findsNothing);
    }
  });

  testWidgets('s’enregistre sur le téléphone et se partage', (tester) async {
    await show(tester);
    await tap(tester, 'PJ');
    await tap(tester, 'Enregistrer sur le téléphone');
    expect(picker.name, 'rapport-de-cloture.pdf');
    expect(picker.bytes, [1, 2]);
    expect(find.text('Fichier enregistré'), findsOneWidget);
    await tap(tester, 'Partager');
    expect(share.shared, [tontines.file.path]);
  });

  testWidgets('dit quand ça échoue et permet de réessayer', (tester) async {
    tontines.offline = true;
    await show(tester);
    await tap(tester, 'PJ');
    expect(find.textContaining('Téléchargement impossible'), findsOneWidget);
    tontines.offline = false;
    await tap(tester, 'Réessayer');
    opener.type = ResultType.noAppToOpen;
    await tap(tester, 'Ouvrir');
    expect(find.textContaining('Aucune application'), findsOneWidget);
  });

  test('nom du fichier : sans horodatage ni chemin', () {
    expect(
        attachmentName('attachment; filename="1798854120000-rapport-de-cloture.pdf"'),
        'rapport-de-cloture.pdf');
    expect(attachmentName('attachment; filename="../../a.pdf"'), 'a.pdf');
    expect(attachmentName('attachment'), 'rapport');
    expect(attachmentName(null), 'rapport');
  });
}
