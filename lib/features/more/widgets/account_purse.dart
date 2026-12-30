import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/common/page/aura_bones.dart';
import 'package:syriapharmacy/common/page/aura_figures.dart';
import 'package:syriapharmacy/common/page/aura_receipt.dart';
import 'package:syriapharmacy/features/profile/controllers/profile_contrroller.dart';
import 'package:syriapharmacy/helper/price_converter.dart';
import 'package:syriapharmacy/helper/route_healper.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_pane.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

/// What the customer keeps with the shop: the money, and beside it the points, each half a door to its own page.
class AccountPurse extends StatelessWidget {
  const AccountPurse(
      {super.key, required this.hasWallet, required this.hasPoints});

  final bool hasWallet;
  final bool hasPoints;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>();
    final balance = profile.balance;

    return AuraPane(
      kind: PaneKind.lamp,
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (hasWallet)
            Expanded(
              flex: 6,
              child: _Half(
                title: 'wallet',
                amount: balance == null
                    ? null
                    : PriceConverter.convertPrice(context, balance),
                onTap: () => RouterHelper.getWalletRoute(
                    action: RouteAction.push, isBackButtonExist: true),
              ),
            ),
          if (hasWallet && hasPoints)
            const RotatedBox(quarterTurns: 1, child: AuraDots()),
          if (hasPoints)
            Expanded(
              flex: 5,
              child: _Half(
                title: 'loyalty_point',
                amount: balance == null
                    ? null
                    : (profile.loyaltyPoint ?? 0).toStringAsFixed(0),
                onTap: () => RouterHelper.getLoyaltyPointScreenRoute(
                    action: RouteAction.push),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Half extends StatelessWidget {
  const _Half({required this.title, required this.amount, required this.onTap});

  /// A key of the language files.
  final String title;

  /// Nothing while the shop has not answered.
  final String? amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = AuraLook.of(context);
    final ink = look.garden.lampCardInk;

    return InkWell(
      onTap: onTap,
      borderRadius: look.cardCorners,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated(title, context)!,
              style: textBold.copyWith(fontSize: 14, height: 1.4, color: ink)),
          const SizedBox(height: 4),
          SizedBox(
            height: 40,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: amount == null
                  ? const AuraBones(child: AuraBone(width: 88, height: 22))
                  : AuraMoney(amount!, size: 32, color: ink, smallColor: ink),
            ),
          ),
        ]),
      ),
    );
  }
}
