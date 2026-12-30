import 'package:syriapharmacy/theme/experience/aura_scene.dart';

/// What a request can be about.
enum RequestKind {
  shop('Website problem', 'website_problem', AuraScene.candleOut),
  partner('Partner request', 'partner_request', AuraScene.rings),
  complaint('Complaint', 'complaint', AuraScene.megaphone),
  question('Info Inquiry', 'info_inquiry', AuraScene.searchNone);

  const RequestKind(this.sent, this.words, this.scene);

  /// As the shop's own side writes it.
  final String sent;

  /// The key of its name.
  final String words;
  final AuraScene scene;

  static RequestKind? of(String? sent) {
    for (final kind in values) {
      if (kind.sent.toLowerCase() == sent?.trim().toLowerCase()) return kind;
    }
    return null;
  }
}
