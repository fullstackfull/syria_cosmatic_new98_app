import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriapharmacy/data/datasource/remote/dio/dio_client.dart';
import 'package:syriapharmacy/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriapharmacy/features/privacy/privacy_consent.dart';
import 'package:syriapharmacy/features/splash/domain/models/config_model.dart';
import 'package:syriapharmacy/services/meta_tracking_service.dart';

/// The app of this shop has told Meta of its visits and sales since before the shared app, which is built with that off. Since the shop asks its
/// customers first, it does so after their yes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ConfigModel panel({required bool on}) => ConfigModel()
    ..metaAppTracking = MetaAppTracking.fromJson(<String, dynamic>{
      for (final String phone in <String>['android', 'ios'])
        phone: <String, dynamic>{'enabled': on, 'events': <String, dynamic>{}},
    });

  test('the visits and the sales are told after a yes, while the panel has it',
      () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('flutter.oddbit.id/facebook_app_events'),
            (_) async => null);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences settings = await SharedPreferences.getInstance();
    final PrivacyConsent consent = PrivacyConsent(settings);
    await consent.hear(<String, Object>{
      'ask': true,
      'starts_before_the_answer': false,
      'days': 180,
    });
    final MetaTrackingService meta = MetaTrackingService()
      ..initialize(
          dioClient: DioClient('', Dio(),
              loggingInterceptor: LoggingInterceptor(),
              sharedPreferences: settings),
          settings: settings);

    expect(MetaTrackingService.enabled, isTrue);
    await meta.updateConfig(panel(on: true));
    expect(meta.isTrackingEnabled, isFalse);

    await consent.say(yes: true);
    expect(meta.isTrackingEnabled, isTrue);

    await meta.updateConfig(panel(on: false));
    expect(meta.isTrackingEnabled, isFalse);
  });
}
