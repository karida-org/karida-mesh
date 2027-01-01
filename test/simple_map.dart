import 'package:karida_mesh/app/map/map_input.dart';
import 'package:material_ui/material_ui.dart';

/// Stands for the real map in tests: people and waypoints are buttons
/// with their text.
class SimpleMap extends StatelessWidget {
  const SimpleMap(this.input, {super.key});
  final MapInput input;

  /// What the page told the map last.
  static late MapInput last;

  @override
  Widget build(BuildContext context) {
    last = input;
    return Column(
      children: [
        for (final m in input.marks)
          TextButton(onPressed: () => input.onMark(m.num), child: Text(m.text)),
        for (final p in input.pins)
          if (input.onPin case final onPin?)
            TextButton(onPressed: () => onPin(p.id), child: Text(p.name ?? '')),
      ],
    );
  }
}
