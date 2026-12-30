import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// What the iPhone reads itself, before any Dart code runs.
void main() {
  final info = File('ios/Runner/Info.plist').readAsStringSync();
  final question = RegExp('NS[A-Za-z]+UsageDescription');

  Map<String, String> texts(String language) => {
    for (final m in RegExp('^"(.+)" = "(.+)";', multiLine: true).allMatches(
      File('ios/Runner/$language.lproj/InfoPlist.strings').readAsStringSync(),
    ))
      m[1]!: m[2]!,
  };

  test('the questions of the iPhone exist in Japanese and English', () {
    final asked = {for (final m in question.allMatches(info)) m[0]!};
    expect(asked, isNotEmpty);
    expect(texts('en').keys.toSet(), asked);
    expect(texts('ja').keys.toSet(), asked);
    for (final text in texts('en').values) {
      expect(info, contains('<string>$text</string>'));
    }
  });

  test('Bluetooth goes on in the background', () {
    expect(info, contains('<string>bluetooth-central</string>'));
  });

  test('the files for the iPhone are part of the app', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    expect(project, contains('PrivacyInfo.xcprivacy in Resources'));
    expect(project, contains('InfoPlist.strings in Resources'));
    expect(File('ios/Runner/PrivacyInfo.xcprivacy').existsSync(), isTrue);
  });
}
