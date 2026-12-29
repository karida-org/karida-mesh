import 'package:material_ui/material_ui.dart';

import '../../theme/mesh_theme.dart';

/// The languages of the emails and of the website.
String languageOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ja' ? 'ja' : 'en';

/// The parts of a page, one below the other. Screen readers read each on its
/// own. Otherwise the texts would become part of the name of the text field.
class Parts extends StatelessWidget {
  const Parts(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      for (final part in children) Semantics(container: true, child: part),
    ],
  );
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: MeshColors.of(context).heading,
      ),
    ),
  );
}

class Muted extends StatelessWidget {
  const Muted(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(color: MeshColors.of(context).muted));
}

/// Screen readers say it as soon as it appears.
class ProblemText extends StatelessWidget {
  const ProblemText(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
