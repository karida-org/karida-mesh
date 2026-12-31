import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../phone.dart';
import '../map_buttons.dart';
import '../map_settings.dart';
import 'track_pace.dart';
import 'track_phone.dart';
import 'track_recorder.dart';
import 'track_start_sheet.dart';
import 'track_text.dart';

/// Starts a recording, with everything the user has to choose, know and allow
/// before. True if it runs then.
Future<bool> startTrack(
  BuildContext context,
  TrackRecorder recorder,
  MapSettings settings,
  DevicePace? device,
) async {
  final rests = await TrackPhone().canRest();
  final asks = await _asksForPlace();
  if (!context.mounted) return false;
  final before = settings.trackChoice;
  final choice = await showTrackStart(
    context,
    choice: before,
    device: device,
    explain: asks || !settings.trackExplained,
    rests: rests,
  );
  if (choice == null || !context.mounted) return false;
  // Without the device its choice is not possible today, but stays for later.
  final instead =
      before == TrackChoice.device &&
      device?.pace == null &&
      choice == TrackChoice.detailed;
  settings.trackChoice = instead ? before : choice;
  if (!await _hasPlace(context)) return false;
  settings.trackExplained = true;
  if (!context.mounted || !await _hasBattery(context)) return false;
  if (!context.mounted) return false;
  final problem = await recorder.start(choice.pace ?? device!.pace!);
  if (problem != null && context.mounted) await _tell(context, problem);
  return problem == null;
}

/// After a pause or an interruption. True if it runs then.
Future<bool> resumeTrack(BuildContext context, TrackRecorder recorder) async {
  // Taken back since the start: the phone asks once more.
  if (await _asksForPlace()) {
    if (!context.mounted || !await _explainPlace(context)) return false;
  }
  if (!context.mounted || !await _hasPlace(context)) return false;
  if (!context.mounted || !await _hasBattery(context)) return false;
  if (!context.mounted) return false;
  final problem = await recorder.resume();
  if (problem != null && context.mounted) await _tell(context, problem);
  return problem == null;
}

Future<void> finishTrack(BuildContext context, TrackRecorder recorder) async {
  if (await recorder.finish() || !context.mounted) return;
  await _tell(context, TrackProblem.storage);
}

/// The app was closed in the middle of a recording. What now?
Future<void> askInterrupted(
  BuildContext context,
  TrackRecorder recorder,
) async {
  final t = L10n.of(context);
  final goOn = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.trackStoppedTitle),
      content: Text(
        t.trackStoppedText(trackMoment(t, recorder.seen!, DateTime.now())),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(x, false),
          child: Text(t.finishHere),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.continueRecording),
        ),
      ],
    ),
  );
  if (goOn == null || !context.mounted) return;
  goOn
      ? await resumeTrack(context, recorder)
      : await finishTrack(context, recorder);
}

/// Whether the phone will ask for the location. The explanation comes before.
Future<bool> _asksForPlace() async =>
    await Phone.location(ask: false) == 'denied';

Future<bool> _explainPlace(BuildContext context) async {
  final t = L10n.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.recordTrack),
      content: Text(t.trackLocationUse),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.continueRecording),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Asks for the location if that is still open.
Future<bool> _hasPlace(BuildContext context) async {
  final place = await Phone.location(ask: true);
  if (!context.mounted) return false;
  if (place != 'granted') {
    await showLocationProblem(context, off: place == 'off');
    return false;
  }
  return true;
}

/// Warns about the battery saver.
Future<bool> _hasBattery(BuildContext context) async {
  final saver = (await Phone.info())['lowPower'] == true;
  if (!saver) return true;
  if (!context.mounted) return false;
  final t = L10n.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.saverTitle),
      content: Text(t.saverText),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(x, true),
          child: Text(t.startAnyway),
        ),
      ],
    ),
  );
  return yes ?? false;
}

Future<void> _tell(BuildContext context, TrackProblem problem) {
  final t = L10n.of(context);
  return showDialog<void>(
    context: context,
    builder: (x) => AlertDialog(
      scrollable: true,
      title: Text(t.recordTrack),
      content: Text(switch (problem) {
        TrackProblem.exact => t.trackExact,
        TrackProblem.refused => t.trackRefused,
        TrackProblem.storage => t.trackFull,
      }),
      actions: [
        TextButton(onPressed: () => Navigator.pop(x), child: Text(t.close)),
        if (problem == TrackProblem.exact)
          TextButton(
            onPressed: () {
              Navigator.pop(x);
              Phone.openSettings();
            },
            child: Text(t.openSettings),
          ),
      ],
    ),
  );
}
