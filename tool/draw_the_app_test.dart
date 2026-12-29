import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriapharmacy/common/basewidget/product_widget.dart';
import 'package:syriapharmacy/features/auth/screens/login_screen.dart';
import 'package:syriapharmacy/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriapharmacy/helper/route_healper.dart';
import 'package:syriapharmacy/main.dart' as app;
import 'package:syriapharmacy/utill/app_constants.dart';

import '../test/served_world/a_customer.dart';
import '../test/served_world/a_phone_of_the_tests.dart';
import '../test/served_world/served_world.dart';
import '../test/the_apps_letters.dart';

/// Draws the pages of the whole app, in the look and the language asked for, for somebody who has to approve how it looks.
///
/// It is not a test of anything and `flutter test` does not run it, because it stands outside `test/`. By hand, against a shop of the tests:
///
///     LOOK=dark LANGUAGE=en PICTURES=/some/folder SERVED_WORLD_ADDRESS=http://127.0.0.1:8811 flutter test \
///       --dart-define=SHOP_ADDRESS=http://127.0.0.1:8811 tool/draw_the_app_test.dart
///
/// `ONLY=home,product` draws those pages alone, `TALL=2400` a longer screen, to see a whole page at once, and `WIDTH=360` a narrower phone.
/// `DENSITY=3` draws them as fine as a phone shows them, which is finer than the two pixels to a point that are drawn otherwise.
/// `CUSTOMER_EMAIL` and `CUSTOMER_PASSWORD` sign in as somebody else than the customer of a served world, `PRODUCT=79:its-slug` opens another product
/// than the first one of the home page. `STILL=1` draws the pages as somebody sees them who asked their phone for less movement.
final Map<String, String> _asked = Platform.environment;

final Size _phone = Size(double.parse(_asked['WIDTH'] ?? '392'),
    double.parse(_asked['TALL'] ?? '850'));
final double _density = double.parse(_asked['DENSITY'] ?? '2');

/// What a guest may open, and what is there for who has signed in.
final Map<String, void Function()> _pagesOfAGuest = <String, void Function()>{
  'onboarding': () => RouterHelper.getOnboardingRoute(action: RouteAction.push),
  'update': () => RouterHelper.getUpdateRoute(action: RouteAction.push),
  'maintenance': () =>
      RouterHelper.getMaintenanceRoute(action: RouteAction.push),
  'account-of-a-guest': () =>
      RouterHelper.getMoreRoute(action: RouteAction.push),
  'cart-of-a-guest': () =>
      RouterHelper.getCartScreenRoute(action: RouteAction.push),
  'forgotten': () =>
      RouterHelper.getForgetPasswordScreenRoute(action: RouteAction.push),
  'sign-up': () => RouterHelper.getAuthScreenRoute(action: RouteAction.push),
};
final Map<String, void Function()> _pages = <String, void Function()>{
  'account': () => RouterHelper.getMoreRoute(action: RouteAction.push),
  'profile': () =>
      RouterHelper.getProfileScreen1Route(action: RouteAction.push),
  'orders': () => RouterHelper.getOrderScreenRoute(action: RouteAction.push),
  'wallet': () => RouterHelper.getWalletRoute(action: RouteAction.push),
  'addresses': () =>
      RouterHelper.getAddressListScreen(action: RouteAction.push),
  'coupons': () =>
      RouterHelper.getCouponListScreenRoute(action: RouteAction.push),
  'wishlist': () => RouterHelper.getWishListRoute(action: RouteAction.push),
  'notifications': () =>
      RouterHelper.getNotificationRoute(action: RouteAction.push),
  'settings': () => RouterHelper.getSettingsRoute(action: RouteAction.push),
  'categories': () => RouterHelper.getCategoryScreenRoute(),
  'search': () => RouterHelper.getSearchRoute(action: RouteAction.push),
  'conversations': () =>
      RouterHelper.getInboxScreenRoute(action: RouteAction.push),
};

void main() {
  final LiveTestWidgetsFlutterBinding binding = LiveTestWidgetsFlutterBinding()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets(' ', (WidgetTester tester) async {
    expect(AppConstants.baseUrl, ServedWorld.address);
    tester.view.physicalSize = _phone * _density;
    tester.view.devicePixelRatio = _density;
    addTearDown(tester.view.reset);
    await binding.setSurfaceSize(_phone);
    addTearDown(() => binding.setSurfaceSize(null));
    if (_asked['STILL'] == '1') {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
    }
    HttpOverrides.global = OnlyThisMachine();
    await beAPhone(binding);
    await readTheAppsLetters();
    final bool isEnglish = _asked['LANGUAGE'] == 'en';
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.intro: false,
      AppConstants.theme: _asked['LOOK'] == 'dark',
      AppConstants.languageCode: isEnglish ? 'en' : 'ar',
      AppConstants.countryCode: isEnglish ? 'US' : 'SA',
    });
    await Firebase.initializeApp();

    final _APainter painter = _APainter(tester);
    await app.main();
    painter.customer.listenToTheApp();
    FlutterError.onError = painter.remember;
    await painter.drawAsAGuest();
    await painter.signIn();
    await painter.drawTheHomePage();
    await painter.drawAProductAndTheCart();
    for (final MapEntry<String, void Function()> page in _pages.entries) {
      await painter.open(page.key, page.value);
    }
  }, timeout: const Timeout(Duration(minutes: 25)));
}

class _APainter {
  _APainter(this.tester) : customer = ACustomer(tester);

  final WidgetTester tester;
  final ACustomer customer;
  final Set<String> _wrong = <String>{};
  final Set<String>? _only = _asked['ONLY']?.split(',').toSet();
  String _page = 'start';

  void remember(FlutterErrorDetails details) {
    if (_wrong
        .add('$_page: ${details.exceptionAsString().split('\n').first}')) {
      debugPrint('WRONG ${_wrong.last}');
    }
  }

  bool wants(String name) => _only?.contains(name) ?? true;

  Future<void> _waitFor(Finder wanted) async {
    for (int past = 0; past < 600 && wanted.evaluate().isEmpty; past++) {
      await _wait(100);
    }
  }

  Future<void> _wait(int milliseconds) async {
    for (int past = 0; past < milliseconds; past += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      tester.takeException();
    }
  }

  /// Nothing is asked of the shop any more, and every picture has come or failed.
  Future<void> _waitUntilAllIsThere() async {
    await customer.hearTheServerOut();
    int quiet = 0;
    for (int past = 0; past < 30000 && quiet < 1000; past += 100) {
      await _wait(100);
      quiet = PaintingBinding.instance.imageCache.pendingImageCount == 0
          ? quiet + 100
          : 0;
    }
  }

  Future<void> drawAsAGuest() async {
    await _waitFor(find.byType(DashBoardScreen));
    await _waitUntilAllIsThere();
    await _keep('home-of-a-guest');
    for (final MapEntry<String, void Function()> page
        in _pagesOfAGuest.entries) {
      await open(page.key, page.value);
    }
  }

  Future<void> signIn() async {
    RouterHelper.getLoginRoute(action: RouteAction.push);
    final Finder fields = find.descendant(
        of: find.byType(LoginScreen), matching: find.byType(TextField));
    await _waitFor(fields);
    await _waitUntilAllIsThere();
    await _keep('sign-in');
    await tester.enterText(
        fields.at(0), _asked['CUSTOMER_EMAIL'] ?? 'customer-one@example.test');
    await tester.enterText(
        fields.at(1), _asked['CUSTOMER_PASSWORD'] ?? 'password-of-the-test');
    await _wait(500);
    await customer.tap(find.text(customer.words('login')));
    await customer.seeTheEndOf(find.byType(LoginScreen));
    await customer.hearItOut();
    await _waitFor(find.byType(ProductWidget));
    await _waitUntilAllIsThere();
  }

  Future<void> drawTheHomePage() async {
    await _keep('home');
    for (final String part in <String>['home-2', 'home-3', 'home-4']) {
      if (!wants(part)) continue;
      await tester.drag(
          find
              .descendant(
                  of: find.byType(DashBoardScreen),
                  matching: find.byType(CustomScrollView))
              .first,
          Offset(0, -_phone.height * .7));
      await _waitUntilAllIsThere();
      await _keep(part);
    }
  }

  /// The product asked for, or the first of the home page; and then the cart with it.
  Future<void> drawAProductAndTheCart() async {
    if (!<String>['product', 'product-2', 'cart', 'cart-2'].any(wants)) return;
    final List<String> asked = (_asked['PRODUCT'] ?? '').split(':');
    final int id;
    final String slug;
    if (asked.length == 2) {
      (id, slug) = (int.parse(asked[0]), asked[1]);
    } else {
      final ProductWidget first =
          find.byType(ProductWidget).evaluate().first.widget as ProductWidget;
      (id, slug) = (first.productModel.id!, first.productModel.slug!);
    }
    _page = 'product';
    RouterHelper.getProductDetailsRoute(
        action: RouteAction.push, productId: id, slug: slug);
    final Finder wanted = find.text(customer.words('add_to_cart'));
    await _waitFor(wanted);
    await _waitUntilAllIsThere();
    await _keep('product');
    if (wants('product-2')) {
      await tester.dragFrom(Offset(_phone.width / 2, _phone.height * .7),
          Offset(0, -_phone.height * .6));
      await _waitUntilAllIsThere();
      await _keep('product-2');
    }
    if (wanted.evaluate().isNotEmpty) await customer.tap(wanted);
    await _wait(1500);
    await customer.hearItOut();
    await open('cart',
        () => RouterHelper.getCartScreenRoute(action: RouteAction.push));
    await customer.goBack();
  }

  Future<void> open(String name, void Function() page) async {
    if (!wants(name)) return;
    _page = name;
    page();
    await _wait(1200);
    await _waitUntilAllIsThere();
    await _keep(name);
    await customer.goBack();
  }

  Future<void> _keep(String name) async {
    _page = name;
    if (!wants(name)) return;
    final OffsetLayer layer =
        tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final ui.Image picture =
        await layer.toImage(Offset.zero & _phone * _density);
    final ByteData? bytes =
        await picture.toByteData(format: ui.ImageByteFormat.png);
    File('${_asked['PICTURES'] ?? 'build/pictures'}/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    debugPrint('DRAWN $name');
  }
}
