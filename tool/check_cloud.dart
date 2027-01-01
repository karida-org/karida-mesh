// Checks the settings of the server for accounts before a release is built.
//
//   dart tool/check_cloud.dart cloud.release.json
import 'dart:convert';
import 'dart:io';

// Works before `flutter pub get`, unlike a package: import.
// ignore: avoid_relative_lib_imports
import '../lib/app/account/cloud_settings.dart';

void main(List<String> args) {
  try {
    final all = jsonDecode(File(args.single).readAsStringSync()) as Map;
    String value(String name) => all[name] as String? ?? '';
    final settings = CloudSettings.check(
      value('CLOUD_URL'),
      value('CLOUD_KEY'),
      value('CLOUD_SITE'),
    );
    if (settings == null) throw ArgumentError('The settings are empty.');
    for (final address in [settings.url, settings.site]) {
      if (!address.startsWith('https://')) {
        throw ArgumentError('$address does not start with https://');
      }
    }
    stdout.writeln('Accounts: ${settings.url}, website ${settings.site}');
    if ('${all['CLOUD_BACKUP']}' == 'true') {
      stdout.writeln(
        'With saving in Karida Cloud: only if the server, the privacy policy '
        'and the store forms are ready for it.',
      );
    }
  } on ArgumentError catch (e) {
    _fail(e.message.toString());
  } on Object {
    // Without the details: they can hold a part of the file.
    _fail('It cannot be read.');
  }
}

Never _fail(String why) {
  stderr.writeln('The settings for accounts are not right. $why');
  exit(1);
}
