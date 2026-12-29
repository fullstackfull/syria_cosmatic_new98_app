import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/features/dynamic_theme/controllers/dynamic_theme_controller.dart';
import 'package:syriapharmacy/features/splash/widgets/aura_launch.dart';
import 'package:syriapharmacy/theme/aura_identity.dart';
import 'package:syriapharmacy/theme/experience/aura_brand.dart';

import 'worn.dart';

/// The approved mark is drawn as approved: its own proportions, its own colour, never turned round.
void main() {
  Widget page(Widget child, String language) =>
      Provider<DynamicThemeController?>.value(
          value: null, child: wearing(lookOf(), child, language: language));

  for (final language in ['en', 'ar']) {
    for (final onDark in [false, true]) {
      testWidgets('in $language, on ${onDark ? 'dark' : 'pale'}',
          (tester) async {
        await tester.pumpWidget(page(
            Center(child: AuraBrand(height: 200, onDark: onDark)), language));
        final approved =
            onDark ? AuraIdentity.logoOnDark : AuraIdentity.logoOnLight;
        final (:finder, :mark) = _drawn(tester);

        expect(mark.isTurned, isFalse);
        expect(mark.isRecoloured, isFalse);
        expect(mark.file, approved.file);
        expect(mark.shape, closeTo(approved.shape, .001));
        expect(find.ancestor(of: finder, matching: find.byType(ColorFiltered)),
            findsNothing);
      });

      testWidgets(
          'in $language, on ${onDark ? 'dark' : 'pale'}, whoever hears the page hears the name of the shop',
          (tester) async {
        await tester.pumpWidget(page(
            Center(child: AuraBrand(height: 200, onDark: onDark)), language));

        expect(tester.getSemantics(find.byType(AuraBrand)).label,
            AuraIdentity.nameIn(language));
      });
    }
  }

  testWidgets('the opening waits for the app, and goes once it is there',
      (tester) async {
    final told = <String>[];
    await tester.pumpWidget(page(
        AuraLaunch(
            appReady: Future<void>.delayed(const Duration(seconds: 2)),
            onFinished: () => told.add('finished')),
        'ar'));

    await tester.pump(const Duration(milliseconds: 1900));
    expect(told, isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 330));
    await tester.pump();
    expect(told, ['finished']);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
        'the head of a ${brightness.name} page carries the approved logo',
        (tester) async {
      await tester.pumpWidget(Provider<DynamicThemeController?>.value(
          value: null,
          child: wearing(lookOf(const {}, brightness), const AuraPageLogo())));

      expect(tester.widget<AuraBrand>(find.byType(AuraBrand)).onDark,
          brightness == Brightness.dark);
    });
  }
}

/// What is drawn of the logo, whether its file is a drawing or a photograph.
({
  Finder finder,
  ({String file, double shape, bool isTurned, bool isRecoloured}) mark
}) _drawn(WidgetTester tester) {
  final drawing = find.byType(SvgPicture);
  if (drawing.evaluate().isNotEmpty) {
    final mark = tester.widget<SvgPicture>(drawing);
    return (
      finder: drawing,
      mark: (
        file: (mark.bytesLoader as SvgAssetLoader).assetName,
        shape: mark.width! / mark.height!,
        isTurned: mark.matchTextDirection,
        isRecoloured: mark.colorFilter != null,
      )
    );
  }
  final photograph = find.byType(Image);
  final mark = tester.widget<Image>(photograph);

  return (
    finder: photograph,
    mark: (
      file: (mark.image as AssetImage).assetName,
      shape: mark.width! / mark.height!,
      isTurned: mark.matchTextDirection,
      isRecoloured: mark.color != null,
    )
  );
}
