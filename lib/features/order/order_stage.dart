import 'package:flutter/widgets.dart';
import 'package:syriapharmacy/common/page/aura_fills.dart';
import 'package:syriapharmacy/common/page/aura_parts.dart';
import 'package:syriapharmacy/localization/counted_words.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';

/// How far an order has come, read from the state the server gives it.
abstract final class OrderStage {
  /// What an order goes through when nothing stops it.
  static const List<String> way = [
    'pending',
    'confirmed',
    'processing',
    'out_for_delivery',
    'delivered',
  ];

  /// How many stations of [way] are behind the order, or null when it left the way: cancelled, returned, not delivered.
  static int? reached(String? status) {
    final at = way.indexOf(status ?? '');
    return at < 0 ? null : at + 1;
  }

  static AuraTone tone(String? status) => switch (status) {
        'delivered' || 'confirmed' => AuraTone.good,
        'pending' || 'processing' || 'out_for_delivery' => AuraTone.waiting,
        'canceled' ||
        'failed' ||
        'fail_to_delivered' ||
        'returned' =>
          AuraTone.bad,
        _ => AuraTone.calm,
      };

  static AuraFill fill(String? status) => switch (status) {
        'confirmed' => AuraFill.hatch,
        'processing' => AuraFill.gloss,
        'out_for_delivery' => AuraFill.solid,
        'delivered' => AuraFill.done,
        'canceled' ||
        'failed' ||
        'fail_to_delivered' ||
        'returned' =>
          AuraFill.outline,
        _ => AuraFill.dots,
      };

  static String wordOf(BuildContext context, String? status) =>
      getTranslated(status, context) ?? status ?? '';
}

/// The mark and the word of where an order stands.
class OrderStateMark extends StatelessWidget {
  const OrderStateMark(this.status, {super.key});

  final String? status;

  @override
  Widget build(BuildContext context) =>
      AuraStatus(OrderStage.wordOf(context, status),
          tone: OrderStage.tone(status), fill: OrderStage.fill(status));
}

/// How many products, in words that agree with the number.
String countOfItems(BuildContext context, int count) =>
    countedWords(context, count, 'items');

/// How many of them all together: two creams and one oil are three pieces, and two products.
String countOfPieces(BuildContext context, int count) =>
    countedWords(context, count, 'pieces');
