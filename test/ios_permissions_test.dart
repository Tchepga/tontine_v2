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

  test('les textes sont traduits et inclus dans le projet Xcode', () {
    final project = read('Runner.xcodeproj/project.pbxproj');
    expect(project, contains('InfoPlist.strings in Resources */,'));
    for (final language in ['fr', 'en']) {
      final strings = read('Runner/$language.lproj/InfoPlist.strings');
      for (final key in keys) {
        expect(strings, matches(RegExp('"$key" = "[^"]{20,}";')));
      }
      expect(project, contains('path = $language.lproj/InfoPlist.strings'));
    }
  });
}
