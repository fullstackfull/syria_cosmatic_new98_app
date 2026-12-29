import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/basewidget/custom_image_widget.dart';
import 'package:syriapharmacy/common/page/aura_bones.dart';
import 'package:syriapharmacy/common/page/aura_figures.dart';
import 'package:syriapharmacy/common/page/aura_name.dart';
import 'package:syriapharmacy/common/page/aura_price.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';
import 'package:syriapharmacy/theme/experience/aura_pane.dart';
import 'package:syriapharmacy/theme/experience/aura_press.dart';
import 'package:syriapharmacy/theme/experience/aura_window.dart';
import 'package:syriapharmacy/theme/experience/product_photo.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

/// A product in few words: its photograph in a niche that stands over the edge of its pane, its name
/// and its price. For a strip on another screen, where a whole card would be too much.
class AuraSmallProduct extends StatelessWidget {
  const AuraSmallProduct({
    super.key,
    required this.photo,
    required this.heroTag,
    required this.name,
    required this.price,
    required this.onTap,
    this.saving,
  });

  final String photo;

  /// Ties the photograph to that of the product's page.
  final String heroTag;
  final String name;

  /// As the money writer wrote it.
  final String price;

  /// As [AuraSaving.written] writes it.
  final String? saving;
  final VoidCallback onTap;

  /// How far the niche stands over its pane.
  static const double _over = 14;
  static const Size _niche = Size(68, 86);
  static const double _air = 11;
  static const double _nameSize = 14;
  static const double _priceSize = 18;
  static const double _line = 1.3;

  static double heightOf(BuildContext context) {
    final text = MediaQuery.textScalerOf(context);
    return math.max(
        _niche.height + _air,
        _over +
            _air * 2 +
            text.scale(_nameSize) * _line * 2 +
            4 +
            text.scale(_priceSize) * _line);
  }

  @override
  Widget build(BuildContext context) {
    final look = AuraLook.of(context);

    return AuraPress(
      onTap: onTap,
      outline: RoundOutline(look.cardCorners),
      child: _Places(
        niche: SharedPhoto(
          tag: heroTag,
          child: CustomImageWidget(
              image: photo, fit: BoxFit.cover, drawnWidth: _niche.width),
        ),
        words: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuraName(name,
                style: textBold.copyWith(
                    fontSize: _nameSize,
                    height: _line,
                    color: look.palette.text)),
            const SizedBox(height: 4),
            Row(children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AuraMoney(price,
                      size: _priceSize, color: look.palette.primary),
                ),
              ),
              if (saving case final saving?) ...[
                const SizedBox(width: 8),
                AuraSaving(saving),
              ],
            ]),
          ],
        ),
      ),
    );
  }
}

/// The same while it is on its way.
class AuraSmallProductBones extends StatelessWidget {
  const AuraSmallProductBones({super.key});

  @override
  Widget build(BuildContext context) => _Places(
        niche: const AuraBone(outline: RoundOutline(BorderRadius.zero)),
        words: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuraBone.line(12),
            const SizedBox(height: 7),
            AuraBone.line(12, share: .6),
            const SizedBox(height: 11),
            AuraBone.line(15, share: .45),
          ],
        ),
      );
}

class _Places extends StatelessWidget {
  const _Places({required this.niche, required this.words});

  final Widget niche;
  final Widget words;

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
          top: AuraSmallProduct._over,
          child: AuraPane(
            kind: PaneKind.solid,
            padding: EdgeInsetsDirectional.only(
                start: AuraSmallProduct._air * 2 +
                    AuraSmallProduct._niche.width,
                end: AuraSmallProduct._air),
            child: words,
          ),
        ),
        PositionedDirectional(
          top: 0,
          start: AuraSmallProduct._air,
          child: AuraNiche(
            width: AuraSmallProduct._niche.width,
            height: AuraSmallProduct._niche.height,
            child: niche,
          ),
        ),
      ]);
}
