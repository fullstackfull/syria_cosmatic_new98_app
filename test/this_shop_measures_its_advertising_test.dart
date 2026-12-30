import 'package:flutter_test/flutter_test.dart';
import 'package:syriapharmacy/features/splash/domain/models/config_model.dart';
import 'package:syriapharmacy/services/meta_tracking_service.dart';

/// The app of this shop has told Meta of its visits and sales since before the shared app, which is built with that off.
void main() {
  test('the visits and the sales are told, unless the panel says otherwise',
      () {
    expect(MetaTrackingService.enabled, isTrue);
    expect(MetaTrackingService().isTrackingEnabled, isTrue);

    MetaTrackingService().updateConfig(ConfigModel());

    expect(MetaTrackingService().isTrackingEnabled, isTrue);
  });
}
