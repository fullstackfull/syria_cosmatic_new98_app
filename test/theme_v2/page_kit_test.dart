import '../the_apps_letters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'worn.dart';
import 'package:syriapharmacy/common/basewidget/custom_button_widget.dart';
import 'package:syriapharmacy/common/page/aura_notice.dart';
import 'package:syriapharmacy/common/page/aura_page.dart';
import 'package:syriapharmacy/common/page/aura_parts.dart';
import 'package:syriapharmacy/common/page/aura_review.dart';
import 'package:syriapharmacy/common/page/aura_sheet.dart';
import 'package:syriapharmacy/common/page/aura_skeleton.dart';
import 'package:syriapharmacy/theme/experience/aura_glass.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';

const String _long =
    'مجموعة العناية الكاملة بالبشرة الجافة والحساسة لكل الفصول من سوريا كوزمتكس Complete hydrating collection';

/// The looks the parts are held in: as the shop wears them now, with the hardest corners and the widest lines, and with the softest.
const Map<String, Map<String, dynamic>> _looks = <String, Map<String, dynamic>>{
  'the look of the shop': <String, dynamic>{},
  'square': <String, dynamic>{
    'shape': <String, dynamic>{
      'radius_card': 0,
      'radius_button': 0,
      'border_width': 2,
      'shadow': 'none'
    },
  },
  'round': <String, dynamic>{
    'shape': <String, dynamic>{
      'radius_card': 32,
      'radius_button': 32,
      'shadow': 'deep'
    },
  },
};

/// The parts every page of the app is put together from hold whatever is written in them: long names, twice the size of the letters, a
/// small phone, both languages, light and dark, and each of the looks.
void main() {
  setUpAll(readTheAppsLetters);

  Widget page() => AuraPage(
        title: _long,
        subtitle: _long,
        actions: [
          AuraRoundButton(
              icon: Icons.add, label: _long, onTap: () {}, count: 128),
        ],
        bottom: AuraActionBar(
            child: CustomButton(buttonText: 'Pay now', onTap: () {})),
        slivers: [
          SliverList.list(children: [
            AuraPanel(
              title: _long,
              icon: Icons.star,
              trailing: const AuraStatus(_long, tone: AuraTone.good),
              child: const Column(children: [
                AuraFact(_long, '1,234,567.89 SAR'),
                AuraFact('Total', '1,234,567.89 SAR', isStrong: true),
              ]),
            ),
            AuraRows(title: _long, children: [
              AuraRow(
                  title: _long,
                  subtitle: _long,
                  value: '1,234,567',
                  icon: Icons.star,
                  onTap: () {}),
              AuraRow(title: 'Leave', isDanger: true, onTap: () {}),
            ]),
            AuraPanel(
              child: AuraSteps(steps: const [
                AuraStep(title: _long, note: _long, isDone: true),
                AuraStep(title: _long, isDone: false, hasFailed: true),
              ]),
            ),
            AuraPanel(
              child: AuraAbout(
                picture: '',
                name: _long,
                facts: const [Text(_long)],
                trailing: const AuraStatus('-15%'),
              ),
            ),
            AuraPanel(child: AuraStars(taken: 4, onTake: (_) {})),
            AuraPanel(child: AuraPictures(onAdd: () {})),
            const AuraFold(mark: '12', title: _long, child: Text(_long)),
          ]),
        ],
      );

  for (final MapEntry(key: name, value: groups) in _looks.entries) {
    for (final (language, brightness, text) in <(String, Brightness, double)>[
      ('ar', Brightness.light, 1),
      ('ar', Brightness.dark, 2),
      ('en', Brightness.light, 2),
      ('en', Brightness.dark, 1),
    ]) {
      final how = '$name, $language, ${brightness.name}, letters times $text';

      testWidgets('a page holds: $how', (tester) async {
        tester.view.physicalSize = const Size(320, 3200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(wearing(lookOf(groups, brightness), page(),
            language: language, textScale: text, isReduced: true));
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        expect(find.text('1,234,567.89 SAR'), findsNWidgets(2));
      });

      testWidgets('a sheet holds: $how', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(wearing(
            lookOf(groups, brightness),
            Align(
              alignment: Alignment.bottomCenter,
              child: AuraSheet(
                title: _long,
                note: _long,
                action: CustomButton(buttonText: 'Take it', onTap: () {}),
                rows: [
                  for (var i = 0; i < 30; i++)
                    AuraChoice(
                        title: '$_long $i',
                        subtitle: _long,
                        isChosen: i == 1,
                        onTap: () {}),
                ],
              ),
            ),
            language: language,
            textScale: text,
            isReduced: true));
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        expect(
            tester.getRect(find.text('Take it')).bottom, lessThanOrEqualTo(640),
            reason: 'the button of a long sheet is always on the screen');
      });
    }
  }

  testWidgets('a notice in place of the shop scrolls where it is too long',
      (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wearing(
        lookOf(),
        const AuraNotice(
            object: AuraScene.hourglass,
            title: _long,
            note: '$_long $_long $_long'),
        textScale: 2));

    expect(tester.takeException(), isNull);
  });

  testWidgets('what is on its way holds in rows as low and as high as asked',
      (tester) async {
    tester.view.physicalSize = const Size(320, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final height in <double>[48, 60, 64, 96, 132, 220]) {
      for (final hasPicture in <bool>[true, false]) {
        await tester.pumpWidget(wearing(
            lookOf(),
            AuraSkeleton(
                key: ValueKey('$height$hasPicture'),
                count: 3,
                height: height,
                hasPicture: hasPicture)));
        await tester.pump(const Duration(milliseconds: 100));

        expect(tester.takeException(), isNull,
            reason: '$height high, with a picture: $hasPicture');
      }
    }
  });

  testWidgets("what a page is for floats where the app's own bar floats",
      (tester) async {
    for (final (bar, beside, below) in [
      ('floating', 14.0, 10.0),
      ('docked', 0.0, 0.0),
    ]) {
      await tester.pumpWidget(wearing(
        lookOf({
          'components': {'mobile_nav': bar}
        }),
        const AuraPage(
          title: 'Basket',
          slivers: [],
          bottom: AuraActionBar(child: SizedBox(height: 40)),
        ),
      ));
      await tester.pumpAndSettle();
      final page = tester.getRect(find.byType(AuraPage));
      final glass = tester.getRect(find.descendant(
          of: find.byType(AuraActionBar),
          matching: find.byType(AuraGlass)));
      expect(glass.left - page.left, beside, reason: bar);
      expect(page.right - glass.right, beside, reason: bar);
      expect(page.bottom - glass.bottom, below, reason: bar);
    }
  });

  testWidgets('the marks over the letters of a title are drawn whole',
      (tester) async {
    await tester.pumpWidget(wearing(
        lookOf(), const AuraPage(title: 'الأكثر بحثًا', slivers: []),
        language: 'ar'));
    await tester.pumpAndSettle();
    final title =
        tester.renderObject<RenderParagraph>(find.text('الأكثر بحثًا').first);
    expect(title.size.height,
        greaterThanOrEqualTo(title.getMaxIntrinsicHeight(title.size.width)));
  });
}
