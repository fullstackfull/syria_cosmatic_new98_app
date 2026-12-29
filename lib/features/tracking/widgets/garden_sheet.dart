import 'package:flutter/material.dart';
import 'package:syriapharmacy/features/tracking/widgets/garden_road.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';
import 'package:syriapharmacy/theme/experience/aura_pane.dart';
import 'package:syriapharmacy/theme/experience/aura_stage.dart';

/// The garden an order comes through, and before it a sheet that lies over its near end.
class GardenSheet extends StatelessWidget {
  const GardenSheet(
      {super.key,
      required this.garden,
      required this.child,
      this.shown = 1,
      this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 20)});

  final GardenRoad garden;
  final Widget child;

  /// How much of the garden is seen, from the shop on.
  final double shown;
  final EdgeInsetsGeometry padding;

  static const double _margin = 8;
  static const double _overlap = 34;

  @override
  Widget build(BuildContext context) {
    final corner = AuraLook.of(context).stageCorners.topLeft;

    return Padding(
      padding: const EdgeInsets.fromLTRB(_margin, 4, _margin, 18),
      child: LayoutBuilder(builder: (context, box) {
        final height = box.maxWidth / GardenRoad.aspectRatio * shown;

        return Stack(children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: height,
            child: AuraStage(
              outline: RoundOutline(BorderRadius.vertical(top: corner)),
              padding: EdgeInsets.zero,
              child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: double.infinity,
                  child: garden),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: height - _overlap),
            child: AuraPane(
              kind: PaneKind.solid,
              outline: RoundOutline.all(32),
              padding: padding,
              child: child,
            ),
          ),
        ]);
      }),
    );
  }
}
