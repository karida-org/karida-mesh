import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../app_controller.dart';
import '../page_width.dart';
import 'own_text.dart';
import 'own_trackers.dart';

/// Name and kind of a device. Closes with true after it was saved.
class TrackerForm extends StatefulWidget {
  const TrackerForm(this.c, this.start, {super.key});
  final AppController c;
  final Tracker start;

  @override
  State<TrackerForm> createState() => _TrackerFormState();
}

class _TrackerFormState extends State<TrackerForm> {
  late final _name = TextEditingController(text: widget.start.name);
  late TrackerKind _kind = widget.start.kind;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    try {
      widget.c.trackers.put(Tracker(widget.start.num, name, _kind));
    } on FileSystemException {
      return setState(() => _failed = true);
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final error = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: Text(t.ownEdit)),
      body: PageArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: _name,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: t.ownName),
            ),
            const SizedBox(height: 12),
            Text(t.ownKind),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in TrackerKind.values)
                  ChoiceChip(
                    avatar: Icon(k.icon),
                    showCheckmark: false,
                    label: Text(k.word(t)),
                    selected: k == _kind,
                    onSelected: (_) => setState(() => _kind = k),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(t.ownSaveFailed, style: TextStyle(color: error)),
              ),
            FilledButton(
              onPressed: _name.text.trim().isEmpty ? null : _save,
              child: Text(t.saveWaypoint),
            ),
          ],
        ),
      ),
    );
  }
}
