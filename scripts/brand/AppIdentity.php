<?php

/**
 * Who the shop is, for its two apps: one Dart file, written from `brand/brand.json` and the same in both. Nothing else of an app names a letter family, a file of the
 * logo or the shop itself.
 */
final class AppIdentity
{
    public const FILE = 'lib/theme/aura_identity.dart';

    /** How wide the whole logo stands at the least where no guide says it: the small words under a logo cannot be read on a phone below that. */
    private const LEAST_LOGO = 96;

    private const LINE = 80;

    /** @param  array<string, mixed>  $brand */
    public static function dart(array $brand): string
    {
        ['ar' => $arabic, 'en' => $latin] = $brand['fonts'];
        $ground = self::ground($brand);
        $least = ['logo' => $brand['least']['logo'] ?? self::LEAST_LOGO, 'sign' => $brand['least']['sign'] ?? 0];

        return implode("\n", [
            '// Written by scripts/brand/apply.php from brand/brand.json. Do not edit.',
            "import 'dart:ui' show Color;",
            '',
            '/// A drawing of the brand: its file, how wide it is to its height, and how wide it stands at',
            '/// the least by the guide of the brand.',
            'typedef BrandDrawing = ({String file, double shape, double least});',
            '',
            '/// Who this shop is: its name, its letters, its logo and the ground it opens on.',
            'abstract final class AuraIdentity {',
            self::words('nameInArabic', $brand['name']['ar']),
            self::words('nameInEnglish', $brand['name']['en']),
            '',
            '  /// The name on a page in [languageCode].',
            '  static String nameIn(String? languageCode) =>',
            "      languageCode == 'ar' ? nameInArabic : nameInEnglish;",
            '',
            '  /// The letters of a page in Arabic and of one in English, as pubspec.yaml calls them, and',
            '  /// the words a theme of the server knows them by.',
            self::words('arabicLetters', $arabic['name']),
            self::words('latinLetters', $latin['name']),
            self::words('arabicLettersId', self::id($arabic)),
            self::words('latinLettersId', self::id($latin)),
            '',
            '  /// The whole logo and the small sign, for a pale ground and for a dark one.',
            ...self::drawing('logoOnLight', $brand['logos'], 'on_light', $least['logo']),
            ...self::drawing('logoOnDark', $brand['logos'], 'on_dark', $least['logo']),
            ...self::drawing('signOnLight', $brand['logos'], 'sign_on_light', $least['sign']),
            ...self::drawing('signOnDark', $brand['logos'], 'sign_on_dark', $least['sign']),
            '',
            '  /// The name in words, where not even the sign has the room it asks for.',
            self::colour('inkOnLight', $brand['roles']['light']['text']),
            self::colour('inkOnDark', $brand['roles']['dark']['text']),
            '',
            '  /// The ground the app opens on, the same on the launch screens of Android and iOS, and',
            '  /// whether the logo for a dark ground stands on it.',
            self::colour('launchGround', $ground),
            '  static const bool isLaunchDark = ' . (self::isDark($ground) ? 'true' : 'false') . ';',
            '}',
            '',
        ]);
    }

    /**
     * Where an app has a file of the logo. A brand that has no drawing of its logo, only a photograph of it, names that as `picture` beside `file`: the apps show it as
     * a picture, for a picture within a drawing is painted with ragged edges there.
     *
     * @param  array<string, array{file: string, picture?: string}>  $logos
     */
    public static function file(array $logos, string $which): string
    {
        $name = 'aura-' . strtr($which, ['sign_' => 'monogram-', 'on_' => (str_starts_with($which, 'sign') ? 'on-' : 'logo-on-')]);

        return isset($logos[$which]['picture']) ? "assets/images/{$name}.png" : "assets/svg/{$name}.svg";
    }

    /**
     * The files of the logo an app ships, each with the one of `brand/logo` it is a copy of.
     *
     * @param  array<string, mixed>  $brand
     * @return array<string, string>
     */
    public static function drawings(array $brand): array
    {
        $drawings = [];
        foreach ($brand['logos'] as $which => $logo) {
            $drawings[self::file($brand['logos'], $which)] = 'brand/' . ($logo['picture'] ?? $logo['file']);
        }

        return $drawings;
    }

    /**
     * What the app opens on: the ground the guide shows the logo on, or, where the card names none, the colour of the brand itself.
     *
     * @param  array<string, mixed>  $brand
     */
    private static function ground(array $brand): string
    {
        return $brand['launch']['ground'] ?? $brand['roles']['light']['primary'];
    }

    /**
     * @param  array<string, array{file: string, picture?: string, width: int|float, height: int|float}>  $logos
     * @return list<string>
     */
    private static function drawing(string $name, array $logos, string $which, int $least): array
    {
        return [
            "  static const BrandDrawing {$name} = (",
            "    file: '" . self::file($logos, $which) . "',",
            '    shape: ' . round($logos[$which]['width'] / $logos[$which]['height'], 3) . ',',
            "    least: {$least},",
            '  );',
        ];
    }

    /** A line of `dart format`: what is too long for it goes on below. */
    private static function words(string $name, string $value): string
    {
        $value = "'" . strtr($value, ['\\' => '\\\\', "'" => "\\'", '$' => '\\$']) . "'";
        $line = "  static const String {$name} = {$value};";

        return mb_strlen($line) > self::LINE ? "  static const String {$name} =\n      {$value};" : $line;
    }

    private static function colour(string $name, string $hex): string
    {
        return "  static const Color {$name} = Color(0xFF" . strtoupper(ltrim($hex, '#')) . ');';
    }

    /** @param  array{file: string, id?: string}  $letters */
    private static function id(array $letters): string
    {
        return $letters['id'] ?? str_replace('-', '_', $letters['file']);
    }

    /** Whether white is easier to read on a colour than black. */
    private static function isDark(string $hex): bool
    {
        [$red, $green, $blue] = array_map(function (int $part): float {
            $light = $part / 255;

            return $light <= 0.04045 ? $light / 12.92 : (($light + 0.055) / 1.055) ** 2.4;
        }, sscanf($hex, '#%2x%2x%2x'));

        return 0.2126 * $red + 0.7152 * $green + 0.0722 * $blue < 0.179;
    }
}
