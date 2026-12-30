import 'package:flutter/material.dart';
import 'package:syriapharmacy/theme/experience/experience.dart';
import 'package:syriapharmacy/theme/experience/experience_contract.dart';

/// What the fifteen colours of a theme look like in the garden at night.
///
/// The server writes the contract's own colour wherever a merchant chose none, so a colour that is
/// still the contract's is drawn as the garden has it, and a colour a merchant chose is drawn as
/// they chose it.
abstract final class GardenPalette {
  static const Map<String, String> _day = {
    'on_accent': '#281E44',
    'background': '#EDE8F9',
    'surface': '#F8F4FE',
    'surface_alt': '#E4E1F5',
    'text': '#271C46',
    'muted_text': '#5B4E86',
    'border': '#E1D3F6',
    'highlight': '#8BCFF8',
    'success': '#13624A',
    'warning': '#764506',
    'error': '#8F1A35',
    'glass_tint': '#FEFEFE',
  };

  static const Map<String, String> _night = {
    'primary': '#A4DBF9',
    'on_primary': '#281E44',
    'on_accent': '#281E44',
    'background': '#15082F',
    'surface': '#251C40',
    'surface_alt': '#432677',
    'muted_text': '#B2AACA',
    'border': '#3F2C68',
    'highlight': '#8BCFF8',
    'success': '#2FE0AF',
    'warning': '#F3CE96',
    'error': '#F3AEBA',
    'glass_tint': '#30234F',
  };

  /// Whether the merchant left [role] as the contract has it.
  static bool isUsual(
      ExperiencePalette asked, Brightness brightness, String role) {
    final usual = ExperienceContract.groups[brightness.name]![role]!;
    return asked.word(role) == usual.fallback;
  }

  static ExperiencePalette of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final garden = brightness == Brightness.dark ? _night : _day;
    return asked.replacing({
      for (final MapEntry(key: role, value: colour) in garden.entries)
        if (isUsual(asked, brightness, role)) role: colour,
    });
  }
}

/// The light of the garden at night: everything a surface, a lamp or a figure is painted with that
/// a theme has no name for. What a merchant chose of the theme's own colours is carried into it.
@immutable
class GardenColors {
  const GardenColors._({
    required this.ground,
    required this.lightAbove,
    required this.lightBelow,
    required this.pane,
    required this.paneOver,
    required this.edgeLit,
    required this.edge,
    required this.line,
    required this.strongLine,
    required this.fill,
    required this.strongFill,
    required this.shade,
    required this.secondInk,
    required this.sand,
    required this.sandBright,
    required this.sandText,
    required this.before,
    required this.rest,
    required this.good,
    required this.goodBright,
    required this.goodFill,
    required this.leaf,
    required this.leafBright,
    required this.back,
    required this.backFill,
    required this.warningFill,
    required this.lamp,
    required this.lampInk,
    required this.lampGlow,
    required this.lampCard,
    required this.lampCardInk,
    required this.heat,
    required this.chart,
  });

  factory GardenColors.of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final palette = GardenPalette.of(experience, brightness);
    bool isUsual(String role) => GardenPalette.isUsual(asked, brightness, role);
    final garden = brightness == Brightness.dark ? _night : _day;
    final isDark = brightness == Brightness.dark;

    final sand = isUsual('accent')
        ? null
        : _Readable(palette.accent, on: palette.surface, ink: palette.text);
    final lampCard = isUsual('accent')
        ? garden.lampCard
        : _lampOf(palette.accent, share: .5);

    return garden._with(
      ground: isUsual('background') ? null : _groundOf(palette.background),
      lightAbove: isUsual('accent')
          ? null
          : isDark
              ? palette.accent.withValues(alpha: .14)
              : Color.lerp(palette.accent, Colors.white, .55)!
                  .withValues(alpha: .7),
      lightBelow: isUsual('primary')
          ? null
          : isDark
              ? Color.lerp(palette.primary, Colors.black, .45)!
                  .withValues(alpha: .24)
              : Color.lerp(palette.primary, Colors.white, .65)!
                  .withValues(alpha: .6),
      leaf: isUsual('primary')
          ? null
          : isDark
              ? palette.primary
              : Color.lerp(palette.primary, Colors.white, .3),
      leafBright: isUsual('primary') ? null : palette.primary,
      pane: isUsual('surface')
          ? null
          : [
              for (final share in isDark ? [.62, .72, .8] : [.96, .88, .84])
                palette.surface.withValues(alpha: share),
            ],
      paneOver: isUsual('surface') ? null : palette.surface,
      sand: sand?.asMark,
      sandText: sand?.asText,
      sandBright: sand?.asText,
      lamp: isUsual('primary')
          ? isDark
              ? lampCard
              : null
          : _lampOf(palette.primary, share: .18),
      lampInk: palette.onPrimary,
      lampGlow: isUsual('primary') && isUsual('accent')
          ? null
          : (isDark ? palette.accent : palette.primary).withValues(alpha: .34),
      lampCard: lampCard,
      lampCardInk: palette.onAccent,
    );
  }

  /// The gradient a page stands on, from its top to its foot.
  final List<Color> ground;

  /// The two fields of light on it: the lamp above, the leaves below.
  final Color lightAbove;
  final Color lightBelow;

  /// A pane of the garden, from its top to its foot; and one that lies over others.
  final List<Color> pane;
  final Color paneOver;

  /// The upper edge of a pane under the ceiling's lamp, and of one further down.
  final Color edgeLit;
  final Color edge;
  final Color line;
  final Color strongLine;
  final Color fill;
  final Color strongFill;

  /// The shade a pane throws.
  final Color shade;

  /// Words between the ink and the quiet ones.
  final Color secondInk;

  final Color sand;
  final Color sandBright;
  final Color sandText;

  /// The period before and everything else, beside the one that is chosen.
  final Color before;
  final Color rest;

  final Color good;
  final Color goodBright;
  final Color goodFill;

  /// The living colour of the shop, in which its stages are lit and what grows on them is drawn. It says nothing: what arrived or was
  /// saved is [good].
  final Color leaf;
  final Color leafBright;

  /// What went back, failed or was called off, and nothing else: a rose and never an alarm.
  final Color back;
  final Color backFill;
  final Color warningFill;

  /// What is lit: the button that leads, the chosen place of the bar.
  final LinearGradient lamp;
  final Color lampInk;
  final Color lampGlow;

  /// The one card of a screen that is a lamp itself, the same by day and by night.
  final LinearGradient lampCard;
  final Color lampCardInk;

  /// From nothing to the most, in six steps.
  final List<Color> heat;

  /// Kinds side by side in a chart, always in this order.
  final List<Color> chart;

  static const Alignment _lampFrom = Alignment(-.5, -.87);
  static const Alignment _lampTo = Alignment(.5, .87);

  static const LinearGradient _sandLamp = LinearGradient(
    begin: _lampFrom,
    end: _lampTo,
    colors: [Color(0xFFD3EEFE), Color(0xFF8BCFF8), Color(0xFF4DB6F4)],
    stops: [0, .46, 1],
  );

  static const GardenColors _day = GardenColors._(
    ground: [Color(0xFFF8F5FD), Color(0xFFEBE8F8), Color(0xFFE5E0F5)],
    lightAbove: Color(0xE6CCECFF),
    lightBelow: Color(0xB8CDC0EC),
    pane: [Color(0xF0FFFFFF), Color(0xD1F6F6FC), Color(0xC7F7F6FE)],
    paneOver: Color(0xFFFEFEFE),
    edgeLit: Color(0xFFFFFFFF),
    edge: Color(0xE6FFFFFF),
    line: Color(0x1C2C2351),
    strongLine: Color(0x382C2351),
    fill: Color(0x0E2C2351),
    strongFill: Color(0x1A2C2351),
    shade: Color(0x6B4A248F),
    secondInk: Color(0xFF4C3977),
    sand: Color(0xFF1A82C3),
    sandBright: Color(0xFF1E6CA7),
    sandText: Color(0xFF105387),
    before: Color(0xFF4B8EC5),
    rest: Color(0xFF877FA9),
    good: Color(0xFF1B795D),
    goodBright: Color(0xFF135B45),
    goodFill: Color(0xFFDCF2EA),
    leaf: Color(0xFF7F48E4),
    leafBright: Color(0xFF622FB9),
    back: Color(0xFFBE3A52),
    backFill: Color(0xFFFBE1E4),
    warningFill: Color(0xFFFAE9CC),
    lamp: LinearGradient(
      begin: _lampFrom,
      end: _lampTo,
      colors: [Color(0xFF753AE1), Color(0xFF5B27B1), Color(0xFF2C234F)],
      stops: [0, .48, 1],
    ),
    lampInk: Color(0xFFF5F5FB),
    lampGlow: Color(0x576830C8),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF281E44),
    heat: [
      Color(0x0D2C2351), Color(0xFFE6DDF7), Color(0xFFCBBDEB), //
      Color(0xFFAA8BE8), Color(0xFF7E51E1), Color(0xFF51209C),
    ],
    chart: [
      Color(0xFF7B3FE4), Color(0xFF1583C0), Color(0xFFB97A10), //
      Color(0xFF1E8E6E), Color(0xFFDD05C8), Color(0xFFCF4668),
    ],
  );

  static const GardenColors _night = GardenColors._(
    ground: [Color(0xFF15092E), Color(0xFF15082E), Color(0xFF1C1235)],
    lightAbove: Color(0x244DB6F4),
    lightBelow: Color(0x387B4BE5),
    pane: [Color(0x5C5C38A3), Color(0x752D244F), Color(0x8F22193E)],
    paneOver: Color(0xFF292044),
    edgeLit: Color(0xB3C8EAFE),
    edge: Color(0x2BE0D4F8),
    line: Color(0x1FDFD3F8),
    strongLine: Color(0x3DDFD3F8),
    fill: Color(0x12E0D4F7),
    strongFill: Color(0x24E0D4F7),
    shade: Color(0xD9000000),
    secondInk: Color(0xFFDFD3F7),
    sand: Color(0xFF81CBF8),
    sandBright: Color(0xFFD0ECFC),
    sandText: Color(0xFFA4DBF9),
    before: Color(0xFF5688B5),
    rest: Color(0xFF8274AF),
    good: Color(0xFF1CC89A),
    goodBright: Color(0xFF9FEED6),
    goodFill: Color(0xFF154133),
    leaf: Color(0xFFC3A0FD),
    leafBright: Color(0xFFE8D8FD),
    back: Color(0xFFFD92A6),
    backFill: Color(0xFF5C1021),
    warningFill: Color(0xFF33326C),
    lamp: _sandLamp,
    lampInk: Color(0xFF281E44),
    lampGlow: Color(0x578BCFF8),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF281E44),
    heat: [
      Color(0x0EE0D4F7), Color(0xFF482486), Color(0xFF6537BE), //
      Color(0xFF936AE4), Color(0xFFC9ACFF), Color(0xFFF1E4FE),
    ],
    chart: [
      Color(0xFF9469ED), Color(0xFF40A5D9), Color(0xFFBD8A39), //
      Color(0xFF1FA98D), Color(0xFFCC52D4), Color(0xFFCE6E74),
    ],
  );

  /// A merchant's own page with the same fall of light the garden has.
  static List<Color> _groundOf(Color background) => [
        Color.lerp(
            background, Colors.white, isDarkColor(background) ? .03 : .3)!,
        background,
        Color.lerp(
            background, Colors.black, isDarkColor(background) ? .16 : .035)!,
      ];

  static LinearGradient _lampOf(Color colour, {required double share}) =>
      LinearGradient(
        begin: _lampFrom,
        end: _lampTo,
        colors: [
          Color.lerp(colour, Colors.white, share)!,
          Color.lerp(colour, Colors.white, share * .4)!,
          colour,
        ],
        stops: const [0, .48, 1],
      );

  GardenColors _with({
    List<Color>? ground,
    Color? lightAbove,
    Color? lightBelow,
    Color? leaf,
    Color? leafBright,
    List<Color>? pane,
    Color? paneOver,
    Color? sand,
    Color? sandBright,
    Color? sandText,
    LinearGradient? lamp,
    Color? lampInk,
    Color? lampGlow,
    LinearGradient? lampCard,
    Color? lampCardInk,
  }) =>
      GardenColors._(
        ground: ground ?? this.ground,
        lightAbove: lightAbove ?? this.lightAbove,
        lightBelow: lightBelow ?? this.lightBelow,
        pane: pane ?? this.pane,
        paneOver: paneOver ?? this.paneOver,
        edgeLit: edgeLit,
        edge: edge,
        line: line,
        strongLine: strongLine,
        fill: fill,
        strongFill: strongFill,
        shade: shade,
        secondInk: secondInk,
        sand: sand ?? this.sand,
        sandBright: sandBright ?? this.sandBright,
        sandText: sandText ?? this.sandText,
        before: before,
        rest: rest,
        good: good,
        goodBright: goodBright,
        goodFill: goodFill,
        leaf: leaf ?? this.leaf,
        leafBright: leafBright ?? this.leafBright,
        back: back,
        backFill: backFill,
        warningFill: warningFill,
        lamp: lamp ?? this.lamp,
        lampInk: lampInk ?? this.lampInk,
        lampGlow: lampGlow ?? this.lampGlow,
        lampCard: lampCard ?? this.lampCard,
        lampCardInk: lampCardInk ?? this.lampCardInk,
        heat: heat,
        chart: chart,
      );
}

/// A merchant's colour brought towards the ink until it can be read on [on].
class _Readable {
  const _Readable(this.colour, {required this.on, required this.ink});

  final Color colour;
  final Color on;
  final Color ink;

  Color get asMark => _reaching(3);
  Color get asText => _reaching(4.5);

  Color _reaching(double contrast) => [
        for (double share = 0; share < 1; share += .1)
          Color.lerp(colour, ink, share)!,
      ].firstWhere((candidate) => contrastOf(candidate, on) >= contrast,
          orElse: () => ink);
}
