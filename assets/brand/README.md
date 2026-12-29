# Brand assets

The full lockup, in colour and in white, as vector masters. Kept in the
repository so the marks that go on store listings, decks and print come from one
place — **not bundled into the app**.

Export a raster from these when a store or a print job asks for one, at whatever
size it asks for:

    rsvg-convert -w 2048 -b none lockup_color.svg -o lockup_color.png

What the app itself draws lies in `brand/logo/`: `scripts/brand/apply.php` writes
it into the assets, and `tool/generate_launch_assets.sh` draws the screens the
phone shows before the app is there. Run both whenever a master changes. The
butterfly and the sparkle of the first launch sequence lie in `assets/launch/`;
the app draws them no more.
