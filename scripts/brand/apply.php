<?php

/*
 * The look of the shop, from `brand/brand.json` to every file of the app that is drawn with it: the colours, the logo and who the shop is.
 *
 *   php scripts/brand/apply.php            writes what the brand asks for
 *   php scripts/brand/apply.php --check    writes nothing, and fails where a file is not as the brand asks
 *
 * The letters stand in the folder of the fonts and in pubspec.yaml, placed there by hand with their licence beside them.
 */

require __DIR__ . '/Paint.php';
require __DIR__ . '/Brand.php';
require __DIR__ . '/AppIdentity.php';

$root = dirname(__DIR__, 2);
$brand = new Brand($root);

// The identity comes after the colours: its file stands among those that are drawn, and holds what the brand itself says.
$asked = [AppIdentity::FILE => AppIdentity::dart($brand->brand)] + $brand->redraw();
foreach (AppIdentity::drawings($brand->brand) as $shipped => $kept) {
    $asked[$shipped] = (string) file_get_contents("{$root}/{$kept}");
}
$changed = array_filter($asked, fn (string $holds, string $file): bool => !is_file("{$root}/{$file}") || file_get_contents("{$root}/{$file}") !== $holds, ARRAY_FILTER_USE_BOTH);

if (in_array('--check', $argv, true)) {
    foreach (array_keys($changed) as $file) {
        fwrite(STDERR, "{$file} is not as brand/brand.json asks\n");
    }
    echo count($changed) . " files differ\n";
    exit($changed === [] ? 0 : 1);
}

foreach ($changed as $file => $holds) {
    file_put_contents("{$root}/{$file}", $holds);
}
echo count($changed) . " files written\n";
