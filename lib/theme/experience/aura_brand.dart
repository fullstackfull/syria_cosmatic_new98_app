import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/features/dynamic_theme/controllers/dynamic_theme_controller.dart';
import 'package:syriapharmacy/theme/aura_identity.dart';
import 'package:syriapharmacy/helper/only_https.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';

/// What stands somewhere for the shop, and how large: one of its drawings, or its name in words.
typedef StandingMark = ({BrandDrawing? drawing, Size size});

/// The approved mark, from the file made for a pale ground or from the one for a dark ground, never
/// in any other colour and never turned round for a page read from the right. The shop's own logo
/// takes its place where the theme sets one.
///
/// It is as large as its room allows. The guide of a brand says how wide its logo stands at least:
/// where the room is less than that the small sign stands there, and where even the sign would be
/// too small, the name of the shop in words.
class AuraBrand extends StatelessWidget {
  const AuraBrand({
    super.key,
    required this.height,
    required this.onDark,
    this.width = double.infinity,
    this.isMonogram = false,
  }) : ink = null;

  /// The whole logo at the head of a page, in the room every page keeps for it there.
  const AuraBrand.atTheHead({super.key, required this.onDark})
      : height = _headHeight,
        width = _headWidth,
        isMonogram = false,
        ink = null;

  /// The name in words, for a ground of a colour of its own, where no drawing of a brand may stand.
  const AuraBrand.inWords(
      {super.key,
      required this.height,
      required this.width,
      required Color this.ink})
      : onDark = false,
        isMonogram = true;

  /// The room for the drawing itself, without the clear space around it.
  final double height;
  final double width;
  final bool onDark;

  /// Whether the sign is what is wanted, however much room there is.
  final bool isMonogram;
  final Color? ink;

  /// What stays clear on every side of it, as a part of its height.
  static const double clearSpace = .5;

  static const double _headHeight = 84;
  static const double _headWidth = 136;

  /// How wide the name in words may be to its height where nothing else says it.
  static const double _wordsShape = 2.4;

  /// How tall it stands at the head of a page, for what is measured from there.
  static double heightAtTheHead({required bool onDark}) =>
      fitted(height: _headHeight, width: _headWidth, onDark: onDark)
          .size
          .height;

  /// What stands in a room of [width] by [height].
  static StandingMark fitted(
          {required double height,
          double width = double.infinity,
          required bool onDark,
          bool isMonogram = false}) =>
      _first(_drawings(onDark: onDark, isMonogram: isMonogram),
          (shape) => math.min(height, width / shape)) ??
      (
        drawing: null,
        size: Size(math.min(width, height * _wordsShape), height)
      );

  /// What stands in a circle [across] wide, as a phone cuts the picture of its launch screen.
  static StandingMark fittedInACircle(double across, {required bool onDark}) =>
      _first(_drawings(onDark: onDark),
          (shape) => across / math.sqrt(1 + shape * shape)) ??
      (drawing: null, size: Size.zero);

  static List<BrandDrawing> _drawings(
          {required bool onDark, bool isMonogram = false}) =>
      [
        if (!isMonogram)
          onDark ? AuraIdentity.logoOnDark : AuraIdentity.logoOnLight,
        onDark ? AuraIdentity.signOnDark : AuraIdentity.signOnLight,
      ];

  /// The first of [drawings] that may stand as [tall] as its shape allows it there. A width that was divided and multiplied again may
  /// miss its least by the last digit.
  static StandingMark? _first(
      List<BrandDrawing> drawings, double Function(double shape) tall) {
    for (final drawing in drawings) {
      final height = tall(drawing.shape);
      final width = height * drawing.shape;
      if (width + precisionErrorTolerance >= drawing.least) {
        return (drawing: drawing, size: Size(width, height));
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.maybeLocaleOf(context)?.languageCode;
    final set = context.select<DynamicThemeController?, Object?>((theme) =>
        theme?.tokens.branding['mobile_logo'] ??
        theme?.tokens.branding['logo']);
    final approved = _approved(language);

    return Semantics(
      image: true,
      label: AuraIdentity.nameIn(language),
      excludeSemantics: true,
      child: isMonogram || set is! String || !set.startsWith('http')
          ? approved
          : CachedNetworkImage(
              imageUrl: onlyHttps(set),
              height: height,
              width: width.isFinite ? width : null,
              fit: BoxFit.contain,
              placeholder: (_, __) => approved,
              errorWidget: (_, __, ___) => approved,
            ),
    );
  }

  Widget _approved(String? language) {
    if (ink case final ink?) return _words(language, ink, Size(width, height));
    final mark = fitted(
        height: height, width: width, onDark: onDark, isMonogram: isMonogram);
    final Size(width: wide, height: tall) = mark.size;

    return switch (mark.drawing?.file) {
      null => _words(language,
          onDark ? AuraIdentity.inkOnDark : AuraIdentity.inkOnLight, mark.size),
      final file when file.endsWith('.svg') => SvgPicture.asset(file,
          height: tall, width: wide, matchTextDirection: false),
      final file =>
        Image.asset(file, height: tall, width: wide, fit: BoxFit.contain),
    };
  }

  /// On two lines, so that it is as large as it can be in a small room.
  Widget _words(String? language, Color ink, Size room) => SizedBox.fromSize(
        size: room,
        child: FittedBox(
          child: Text(
            AuraIdentity.nameIn(language)
                .replaceFirst(RegExp(r' (?=\S+$)'), '\n'),
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: language == 'ar'
                    ? AuraIdentity.arabicLetters
                    : AuraIdentity.latinLetters,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: ink),
          ),
        ),
      );
}

/// The approved logo at the head of a page, in the colour its ground asks for.
class AuraPageLogo extends StatelessWidget {
  const AuraPageLogo({super.key, this.height = 84});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(height * AuraBrand.clearSpace),
      child: Center(
          heightFactor: 1,
          child:
              AuraBrand(height: height, onDark: AuraLook.of(context).isDark)),
    );
  }
}
