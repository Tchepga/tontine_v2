import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Sans ces textes, Apple refuse l'application après l'envoi (ITMS-90683) :
/// l'éditeur de rapport contient du code qui accède aux photos.
void main() {
  const keys = [
    'NSPhotoLibraryUsageDescription',
    'NSPhotoLibraryAddUsageDescription',
  ];
  String read(String path) => File('ios/$path').readAsStringSync();

  test("Info.plist explique l'accès aux photos", () {
    final plist = read('Runner/Info.plist');
    for (final key in keys) {
      expect(
        plist,
        matches(RegExp('<key>$key</key>\\s*<string>[^<]{20,}</string>')),
      );
    }
  });

  test('les traductions et la confidentialité sont dans l’application', () {
    final project = read('Runner.xcodeproj/project.pbxproj');
    // La liste de l'application, pas celle des tests Xcode.
    final resources = RegExp(
      r'files = \(([^)]*LaunchScreen\.storyboard in Resources[^)]*)\);',
    ).firstMatch(project)!.group(1);
    expect(resources, contains('InfoPlist.strings in Resources */,'));
    expect(resources, contains('PrivacyInfo.xcprivacy in Resources */,'));
    for (final language in ['fr', 'en']) {
      final strings = read('Runner/$language.lproj/InfoPlist.strings');
      for (final key in keys) {
        expect(strings, matches(RegExp('"$key" = "[^"]{20,}";')));
      }
      expect(project, contains('path = $language.lproj/InfoPlist.strings'));
    }
  });
}
