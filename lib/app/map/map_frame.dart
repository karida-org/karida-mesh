import 'package:material_ui/material_ui.dart';

import '../sideways.dart';

/// The map below its [header]. A [panel] beside it takes the whole height.
class MapFrame extends StatelessWidget {
  const MapFrame({
    required this.header,
    required this.map,
    required this.panel,
    required this.covered,
    super.key,
  });
  final Widget header, map;

  /// Only if the phone is held sideways. Otherwise it belongs to the map.
  final Widget? panel;

  /// A panel covers the right side, this one or another.
  final bool covered;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Column(
        children: [
          Padding(
            padding: EdgeInsets.only(right: covered ? panelWidth(context) : 0),
            child: MediaQuery.removePadding(
              context: context,
              removeRight: covered,
              child: header,
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: map,
            ),
          ),
        ],
      ),
      if (panel case final panel?)
        Positioned(
          top: 0,
          right: 0,
          bottom: 0,
          width: panelWidth(context),
          child: panel,
        ),
    ],
  );
}
