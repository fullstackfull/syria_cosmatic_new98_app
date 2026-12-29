# Syria Pharmacy: the customers' app

Lavkoo's STANDING DEVELOPMENT DELEGATION (https://github.com/fullstackfull/lavkoo/blob/main/docs/gcc/AUTONOMOUS_DEVELOPMENT_CHARTER.md) was given
for Lavkoo's three repositories. It grants nothing in this one, where the owner is asked first.

Flutter 3.47.0, Dart package `syriapharmacy`, for the shop at https://pharmacysyria.com. Its server and panels are in
https://github.com/fullstackfull/web_pharmacy_98, the sellers' app in https://github.com/fullstackfull/sellersyria_new_98_app.

## What is never changed on the way

The Dart package keeps its name in every shop. The application id, the bundle id, the Firebase files, the version, the address of the server and the
release settings are the owner's: a change of code does not touch them. Nothing is published to a store from here.

## Before a screen is drawn or changed

- `docs/design-system.md`: the parts of this app and when to take which.
- `docs/design-references/README.md`: where the ideas came from, and the terms of everything that is shipped with the app.
- `docs/design-register/README.md`: every page, sheet and dialog. A new one needs its row: `dart run tool/design_register.dart build`.

Every word a person reads stands in all language files under `assets/language/`. The country of the shop stands in `lib/utill/home_country.dart`,
and the server's in its `config/home.php`: the two agree. Whether the shop sells in several countries is a switch of its panel, and the app follows it.

## Before a commit

```
flutter pub get
flutter analyze
flutter test
```

`test/flutter_test_config.dart` runs the shared tests as a shop of Saudi Arabia, whichever shop they stand in; `test/the_country_of_this_shop_test.dart`
holds the country of this one.
