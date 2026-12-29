import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/page/aura_page.dart';
import 'package:syriapharmacy/features/cart/domain/models/cart_bill.dart';
import 'package:syriapharmacy/common/page/aura_receipt.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';

/// What the total of the basket is made of, as on a receipt.
class CartSums extends StatelessWidget {
  const CartSums({super.key, required this.bill});

  final CartBill bill;

  @override
  Widget build(BuildContext context) => AuraReceipt(
        margin: const EdgeInsets.fromLTRB(
            AuraPage.gutter, 6, AuraPage.gutter, 20),
        title: getTranslated('order_summary', context),
        sums: [
          AuraSum(getTranslated('sub_total', context)!,
              bill.amount + bill.discount),
          if (bill.shipping > 0)
            AuraSum(getTranslated('shipping_fee', context)!, bill.shipping),
          if (bill.freeDelivery > 0)
            AuraSum(
                getTranslated('free_delivery', context)!, bill.freeDelivery,
                isLess: true),
          if (bill.discount > 0)
            AuraSum(getTranslated('discount', context)!, bill.discount,
                isLess: true),
          if (bill.coupon > 0)
            AuraSum(getTranslated('coupon_voucher', context)!, bill.coupon,
                isLess: true),
          if (bill.tax > 0) AuraSum(getTranslated('tax', context)!, bill.tax),
        ],
      );
}
