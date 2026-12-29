import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/page/aura_figures.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_motion.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';
import 'package:syriapharmacy/theme/experience/aura_stage.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

/// The ways of paying, each with what stands for it.
enum PaymentWay {
  atTheDoor(AuraScene.door),
  wallet(AuraScene.bottleFull),
  online(AuraScene.card),
  transfer(AuraScene.receipt);

  const PaymentWay(this.scene);

  final AuraScene scene;
}

/// What is to be paid, beside a picture of the way that is chosen for it. The picture changes with the choice.
class PaymentStage extends StatelessWidget {
  const PaymentStage(
      {super.key,
      required this.amount,
      required this.way,
      this.label,
      this.what});

  /// As it is written.
  final String amount;

  /// What the amount is, where it is not simply the total.
  final String? label;

  /// What is paid with it.
  final Widget? what;

  /// Null while none is chosen.
  final PaymentWay? way;

  static const double _sceneSize = 112;

  @override
  Widget build(BuildContext context) {
    final night = AuraLook.of(context).night;
    final motion = AuraMotion.of(context);

    return AuraStage(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 12, 8),
      light: const StageLight(at: .8, floor: .82, spread: .5, strength: .85),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label ?? getTranslated('total_payable', context)!,
                  style: textMedium.copyWith(
                      fontSize: 13.5,
                      height: 1.4,
                      color: night.garden.sandBright)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AuraMoney(amount, size: 31, color: night.palette.text),
              ),
              if (what case final what?) ...[const SizedBox(height: 10), what],
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox.square(
          dimension: _sceneSize,
          child: AnimatedSwitcher(
            duration: motion.duration * .8,
            child: AuraStill(way?.scene ?? AuraScene.rings,
                key: ValueKey(way), size: _sceneSize),
          ),
        ),
      ]),
    );
  }
}
