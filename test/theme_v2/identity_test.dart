import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriapharmacy/theme/aura_identity.dart';
import 'package:syriapharmacy/theme/experience/aura_brand.dart';

/// Who the shop is stands in `brand/brand.json` and nowhere else; `lib/theme/aura_identity.dart` is what
/// `scripts/brand/apply.php` made of it for the app.
void main() {
  final brand = json.decode(File('brand/brand.json').readAsStringSync())
      as Map<String, dynamic>;
  final pubspec = File('pubspec.yaml').readAsStringSync();

  dynamic of(String path) =>
      path.split('.').fold<dynamic>(brand, (part, name) => part?[name]);
  Color colour(String path) =>
      Color(int.parse('FF${(of(path) as String).substring(1)}', radix: 16));

  const drawings = {
    'on_light': AuraIdentity.logoOnLight,
    'on_dark': AuraIdentity.logoOnDark,
    'sign_on_light': AuraIdentity.signOnLight,
    'sign_on_dark': AuraIdentity.signOnDark,
  };

  test('the app calls the shop what its card calls it', () {
    expect(AuraIdentity.nameIn('ar'), of('name.ar'));
    expect(AuraIdentity.nameIn('en'), of('name.en'));
    expect(AuraIdentity.nameIn(null), of('name.en'));
  });

  test('it is written in the letters of the card, by both of their names', () {
    expect(AuraIdentity.arabicLetters, of('fonts.ar.name'));
    expect(AuraIdentity.latinLetters, of('fonts.en.name'));
    expect(AuraIdentity.arabicLettersId, of('fonts.ar.id'));
    expect(AuraIdentity.latinLettersId, of('fonts.en.id'));
  });

  test('it opens on the ground of the card, with the logo made for it', () {
    final ground = of('launch.ground') == null
        ? colour('roles.light.primary')
        : colour('launch.ground');

    expect(AuraIdentity.launchGround, ground);
    expect(AuraIdentity.isLaunchDark, ground.computeLuminance() < .179);
    expect(AuraIdentity.inkOnLight, colour('roles.light.text'));
    expect(AuraIdentity.inkOnDark, colour('roles.dark.text'));
  });

  test(
      'every drawing of the logo has the shape and the least width of the card',
      () {
    drawings.forEach((which, drawing) {
      final size = of('logos.$which') as Map<String, dynamic>;
      final least =
          of('least.${which.startsWith('sign') ? 'sign' : 'logo'}') as int?;

      expect(drawing.shape,
          closeTo((size['width'] as num) / (size['height'] as num), .001),
          reason: which);
      if (least != null) expect(drawing.least, least, reason: which);
    });
  });

  test('every file it names is there and goes into the app', () {
    for (final drawing in drawings.values) {
      expect(File(drawing.file).existsSync(), isTrue, reason: drawing.file);
      final folder = drawing.file.substring(0, drawing.file.lastIndexOf('/'));
      expect(pubspec, contains('\n    - $folder/\n'));
    }
  });

  test('both families are there in every weight, with their licence', () {
    for (final letters in const [
      AuraIdentity.arabicLetters,
      AuraIdentity.latinLetters
    ]) {
      final block = RegExp(
              '    - family: $letters\n      fonts:\n((?:        - asset: .*\n(?:          weight: .*\n)?)+)')
          .firstMatch(pubspec);
      expect(block, isNotNull, reason: letters);
      final files = RegExp(r'asset: (\S+)')
          .allMatches(block![1]!)
          .map((file) => file[1]!)
          .toList();
      final licence = '${File(files.first).parent.path}/OFL.txt';

      expect([...files, licence].where((file) => !File(file).existsSync()),
          isEmpty);
      expect(pubspec, contains('\n    - $licence\n'));
      for (final weight in const [400, 700]) {
        expect(block[1], contains('weight: $weight\n'), reason: letters);
      }
    }
  });

  group('no drawing of the brand stands smaller than its guide allows', () {
    for (final onDark in const [false, true]) {
      final (logo, sign) = onDark
          ? (AuraIdentity.logoOnDark, AuraIdentity.signOnDark)
          : (AuraIdentity.logoOnLight, AuraIdentity.signOnLight);

      test('in a room of any size, on ${onDark ? 'dark' : 'pale'}', () {
        for (double height = 8; height <= 240; height += 4) {
          for (double width = 8; width <= 400; width += 4) {
            final mark =
                AuraBrand.fitted(height: height, width: width, onDark: onDark);
            final reason = '$width by $height: $mark';

            expect(mark.size.width, lessThanOrEqualTo(width + .01),
                reason: reason);
            expect(mark.size.height, lessThanOrEqualTo(height + .01),
                reason: reason);
            final mayLogo = [width, height * logo.shape]
                    .reduce((narrow, wide) => narrow < wide ? narrow : wide) >=
                logo.least;
            if (mayLogo) {
              expect(mark.drawing, logo, reason: reason);
            } else {
              expect(mark.drawing, anyOf(isNull, sign), reason: reason);
            }
            if (mark.drawing case final drawing?) {
              expect(mark.size.width, greaterThanOrEqualTo(drawing.least),
                  reason: reason);
              expect(mark.size.aspectRatio, closeTo(drawing.shape, .001),
                  reason: reason);
            }
          }
        }
      });

      test('in the circle of a phone, on ${onDark ? 'dark' : 'pale'}', () {
        for (double across = 40; across <= 400; across += 4) {
          final mark = AuraBrand.fittedInACircle(across, onDark: onDark);
          final size = mark.size;

          expect(Offset(size.width, size.height).distance,
              lessThanOrEqualTo(across + .01));
          if (mark.drawing case final drawing?) {
            expect(size.width, greaterThanOrEqualTo(drawing.least));
          }
        }
      });
    }
  });
}
