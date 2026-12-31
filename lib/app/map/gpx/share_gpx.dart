import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../l10n/app_localizations.dart';

/// Says what is in the file, and then lets the user choose an app for it. The
/// app itself sends nothing.
Future<void> shareGpx(
  BuildContext button, {
  required String title,
  required String note,
  required String name,
  required String Function() content,
}) async {
  final t = L10n.of(button);
  final yes = await showDialog<bool>(
    context: button,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Text(note),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.chooseApp),
        ),
      ],
    ),
  );
  if (!(yes ?? false) || !button.mounted) return;
  // An iPad shows the menu next to the button.
  final box = button.findRenderObject()! as RenderBox;
  final origin = box.localToGlobal(Offset.zero) & box.size;
  Directory? folder;
  try {
    folder = Directory.systemTemp.createTempSync(_folder);
    final file = File('${folder.path}/${gpxFileName(name)}')
      ..writeAsStringSync(content(), flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/gpx+xml')],
        sharePositionOrigin: origin,
      ),
    );
  } on Exception catch (e) {
    if (e is! FileSystemException && e is! PlatformException) rethrow;
    if (!button.mounted) return;
    ScaffoldMessenger.of(button)
        .showSnackBar(SnackBar(content: Text(t.shareFailed)));
  } finally {
    // The phone has made its own copy for the other app.
    try {
      folder?.deleteSync(recursive: true);
    } on FileSystemException {
      // The phone empties this folder by itself.
    }
  }
}

const _folder = 'karida-gpx';

/// Removes what sharing has left on the phone: all of it when a track is
/// deleted, and [old] files at the start of the app. The other app can still be
/// reading a new one.
void clearSharedFiles({bool old = false}) {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  final own = Directory.systemTemp;
  final before = DateTime.now().subtract(
    old ? const Duration(hours: 1) : Duration.zero,
  );
  clearShared(own, before);
  // On Android the package share_plus uses the other folder for such files.
  if (Platform.isAndroid) {
    clearShared(Directory('${own.parent.path}/cache'), before);
  }
}

@visibleForTesting
void clearShared(Directory cache, DateTime before) {
  try {
    for (final f in cache.listSync()) {
      final name = f.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (name != 'share_plus' && !name.startsWith(_folder)) continue;
      try {
        if (!f.statSync().modified.isAfter(before)) {
          f.deleteSync(recursive: true);
        }
      } on FileSystemException {
        // Next time.
      }
    }
  } on FileSystemException {
    // There is no such folder.
  }
}

/// Without characters that other phones and computers do not take.
String gpxFileName(String name) {
  final safe = name
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_')
      .replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  return '${safe.isEmpty ? 'Karida Mesh' : safe}.gpx';
}
