import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/common/page/aura_sheet.dart';
import 'package:syriapharmacy/features/splash/controllers/splash_controller.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

/// The way of a point: from an order, into the bottle, and from there into the wallet.
class HowToUseDialogWidget extends StatelessWidget {
  const HowToUseDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final least =
        context.read<SplashController>().configModel?.loyaltyPointMinimumPoint;

    return AuraSheet(
      title: getTranslated('how_to_use', context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Column(children: [
          _Stop(AuraScene.parcel, getTranslated('note_point_four', context)!),
          if (least != null)
            _Stop(
                AuraScene.bottleLow,
                '${getTranslated('minimum', context)} $least '
                '${getTranslated('how_to_use_point_two', context)!}'),
          _Stop(AuraScene.bottleFull,
              getTranslated('how_to_use_point_one', context)!),
        ]),
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop(this.scene, this.what);

  final AuraScene scene;
  final String what;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          AuraStill(scene, size: 84),
          const SizedBox(width: 16),
          Expanded(
            child: Text(what,
                style: textMedium.copyWith(
                    fontSize: 16,
                    height: 1.55,
                    color: AuraLook.of(context).palette.text)),
          ),
        ]),
      );
}
