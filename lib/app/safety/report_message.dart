import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/message.dart';
import '../../l10n/app_localizations.dart';
import '../app_controller.dart';
import '../phone.dart';

const supportAddress = 'support@karida.info';

/// Opens the email app. False if there is none.
Future<bool> writeToSupport({String subject = '', String body = ''}) async {
  // Not `queryParameters`: email apps would show its "+" instead of a space.
  final query = [
    if (subject.isNotEmpty) 'subject=${Uri.encodeComponent(subject)}',
    if (body.isNotEmpty)
      'body=${Uri.encodeComponent(body.replaceAll('\n', '\r\n'))}',
  ].join('&');
  try {
    return await launchUrl(
      Uri.parse('mailto:$supportAddress${query.isEmpty ? '' : '?$query'}'),
      mode: LaunchMode.externalApplication,
    );
  } on PlatformException {
    return false;
  }
}

/// The user writes to Karida about a person, or about one [message] of them.
/// The app itself sends nothing. The email has no place, no key, no team and
/// no number of a device.
Future<void> reportPerson(
  BuildContext context,
  AppController c,
  int num, {
  Message? message,
}) async {
  final t = L10n.of(context);
  final locale = Localizations.localeOf(context).toLanguageTag();
  // Not `label`: without a name that is the number of the device.
  // And not the name the user has given to an own device.
  final known = c.radioName(num);
  final name = known.isEmpty ? t.reportNoName : known;
  final demo = c.isDemo;
  final go = await showDialog<bool>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.reportTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(t.reportWhat(supportAddress)),
          Text(t.reportLimit),
          Text(t.reportDanger),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(x, false),
          child: Text(t.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.reportWrite),
        ),
      ],
    ),
  );
  if (!(go ?? false)) return;
  final version = (await Phone.info())['version'] ?? '-';
  final subject = demo ? '${t.reportSubject} (Demo)' : t.reportSubject;
  final body = [
    t.reportQuestion,
    '\n\n',
    t.reportName(name),
    if (message != null) ...[
      t.reportText(message.text),
      t.reportTime(DateFormat.yMd(locale).add_Hm().format(message.time)),
    ],
    'Karida Mesh $version',
  ].join('\n');
  if (await writeToSupport(subject: subject, body: body)) return;
  if (context.mounted) await _withoutEmailApp(context, '$subject\n\n$body');
}

Future<void> _withoutEmailApp(BuildContext context, String text) {
  final t = L10n.of(context);
  return showDialog<void>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.noEmailApp),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(t.noEmailAppNote(supportAddress)),
          SelectableText(text),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: text)),
          child: Text(t.copyText),
        ),
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.close)),
      ],
    ),
  );
}
