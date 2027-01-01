import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/mesh_theme.dart';
import '../../page_width.dart';
import '../geo.dart';
import 'found_place.dart';

/// Looks for a place by its name. Closes with the [FoundPlace].
class SearchScreen extends StatefulWidget {
  const SearchScreen(this.search, {required this.near, super.key});
  final PlaceSearch search;

  /// What the map shows. Close places come first.
  final MapCamera near;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _pause = Duration(milliseconds: 300);

  final _words = TextEditingController();
  Timer? _timer;

  /// Counts the changes of the words. An answer to older ones is not shown.
  int _turn = 0;

  /// What was asked last.
  String _asked = '';
  bool _busy = false, _failed = false;

  /// Null: no answer yet.
  FoundPlaces? _found;

  @override
  void dispose() {
    _timer?.cancel();
    _words.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final words = text.trim();
    // Only the marks of the keyboard have changed, or a space.
    if (words == _asked) return setState(() {});
    _asked = words;
    _turn++;
    _timer?.cancel();
    setState(() {
      _busy = words.isNotEmpty;
      if (words.isEmpty) {
        _found = null;
        _failed = false;
      }
    });
    if (words.isNotEmpty) _timer = Timer(_pause, _ask);
  }

  Future<void> _ask() async {
    _timer?.cancel();
    if (_asked.isEmpty) return;
    final turn = ++_turn;
    if (!_busy) setState(() => _busy = true);
    FoundPlaces? found;
    try {
      found = await widget.search(_asked, widget.near);
    } catch (_) {
      // No internet, or the search does not work. The words are not logged.
    }
    if (!mounted || turn != _turn) return;
    setState(() {
      _busy = false;
      _failed = found == null;
      _found = found;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _words,
          autofocus: true,
          maxLength: longestSearch,
          autocorrect: false,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: (_) => _ask(),
          decoration: InputDecoration(
            hintText: t.searchHint,
            counterText: '',
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_words.text.isNotEmpty)
            IconButton(
              onPressed: () {
                _words.clear();
                _onChanged('');
              },
              tooltip: t.searchClear,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: SizedBox(
            height: 3,
            child: _busy
                ? LinearProgressIndicator(semanticsLabel: t.searching)
                : null,
          ),
        ),
      ),
      body: PageArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: _answer(t),
        ),
      ),
    );
  }

  List<Widget> _answer(L10n t) {
    if (_failed) {
      return [
        _note(t.searchFailed),
        Center(
          child: OutlinedButton(onPressed: _ask, child: Text(t.tryAgain)),
        ),
      ];
    }
    final found = _found;
    if (found == null) return [_note(t.searchAbout)];
    if (found.all.isEmpty) return [_note(t.searchNothing)];
    return [
      if (found.similar)
        _note(t.searchSimilar)
      else
        // Only read aloud: that there is an answer now.
        // A new one for each answer, also if the number is the same.
        Semantics(
          key: ObjectKey(found),
          liveRegion: true,
          label: t.searchCount(found.all.length),
          child: const SizedBox(height: 4),
        ),
      for (final p in found.all) _row(t, p),
      _note('© OpenStreetMap contributors', size: 12, live: false),
    ];
  }

  Widget _note(String text, {double? size, bool live = true}) => Semantics(
    liveRegion: live,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Text(
        text,
        style: TextStyle(fontSize: size, color: MeshColors.of(context).muted),
      ),
    ),
  );

  Widget _row(L10n t, FoundPlace p) {
    final m = MeshColors.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text.rich(
        TextSpan(
          text: p.title(t),
          style: const TextStyle(fontWeight: FontWeight.w700),
          children: [
            if (p.second(t) case final other?)
              TextSpan(
                text: '  $other',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: m.muted,
                ),
              ),
          ],
        ),
      ),
      subtitle: Text(p.details(t), style: TextStyle(color: m.muted)),
      onTap: () => Navigator.pop(context, p),
    );
  }
}
