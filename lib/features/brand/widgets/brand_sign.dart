import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/page/aura_brand.dart';
import 'package:syriapharmacy/common/page/aura_whole_words.dart';
import 'package:syriapharmacy/theme/experience/aura_hanging.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';
import 'package:syriapharmacy/theme/experience/aura_stage.dart';
import 'package:syriapharmacy/theme/experience/aura_window.dart';
import 'package:syriapharmacy/theme/experience/words_direction.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

/// The sign of a brand over the shelf of its products, on two cords.
class BrandSign extends StatelessWidget {
  const BrandSign({
    super.key,
    required this.name,
    required this.mark,
    this.hasMark = true,
    this.way,
    this.onTap,
    this.isNailed = false,
  });

  final String name;
  final String? mark;

  /// Without it the name alone stands on the sign.
  final bool hasMark;

  /// What it says under the name where it leads somewhere.
  final String? way;
  final VoidCallback? onTap;

  /// Whether it hangs from two nails of its own, and not from the bar of a page.
  final bool isNailed;

  static const double _cords = 34;

  @override
  Widget build(BuildContext context) {
    final look = AuraLook.of(context);

    return Semantics(
      header: true,
      label: onTap == null ? name : null,
      child: ExcludeSemantics(
        excluding: onTap == null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
          child: AuraHanging(
            child: CustomPaint(
              foregroundPainter: CordsPainter(look.garden.sand,
                  drop: _cords, from: .2, hasEyes: true, hasNails: isNailed),
              child: Padding(
                padding: const EdgeInsets.only(top: _cords),
                child: AuraStage(
                  outline: RoundOutline.all(28),
                  light: const StageLight(at: .5, floor: .9),
                  padding: const EdgeInsets.all(16),
                  onTap: onTap,
                  label: way == null ? name : '$name, $way',
                  child: Row(children: [
                    if (hasMark) ...[
                      AuraWindow(
                        outline: RoundOutline.all(18),
                        isDimmed: false,
                        child: SizedBox.square(
                          dimension: 84,
                          child: AuraMarkPlate(name: name, mark: mark),
                        ),
                      ),
                      const SizedBox(width: 18),
                    ],
                    Expanded(child: _words(look)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _words(AuraLook look) => Column(
        crossAxisAlignment:
            hasMark ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
        children: [
          Builder(
            builder: (context) => AuraWholeWords(Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: directionOf(name),
              textAlign: hasMark ? beginningOf(context) : TextAlign.center,
              style: tajawalBlack.copyWith(
                  fontSize: hasMark ? 28 : 34,
                  height: 1.25,
                  color: look.night.palette.text),
            )),
          ),
          if (way case final way?)
            Text(way,
                style: textMedium.copyWith(
                    fontSize: 14,
                    height: 1.6,
                    color: look.night.garden.sandText)),
        ],
      );
}
