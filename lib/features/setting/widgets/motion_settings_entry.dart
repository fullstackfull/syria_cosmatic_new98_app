import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/page/aura_parts.dart';
import 'package:syriapharmacy/common/page/aura_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';
import 'package:syriapharmacy/theme/controllers/experience_controller.dart';

/// The settings' row where a shopper says how much the app may move. The phone's own
/// "reduce motion" is above whatever is chosen here.
class MotionSettingsEntry extends StatelessWidget {
  const MotionSettingsEntry({super.key});

  static String nameOf(BuildContext context, String? level) =>
      getTranslated('motion_${level ?? 'as_theme'}', context) ?? '';

  @override
  Widget build(BuildContext context) {
    final motion = context.watch<ExperienceController?>();
    if (motion == null) return const SizedBox.shrink();

    return AuraRow(
      icon: Icons.motion_photos_on_outlined,
      title: getTranslated('motion_setting', context) ?? '',
      value: nameOf(context, motion.motionLevel),
      onTap: () => showModalBottomSheet<void>(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (_) => const _Levels()),
    );
  }
}

class _Levels extends StatelessWidget {
  const _Levels();

  @override
  Widget build(BuildContext context) {
    final motion = context.watch<ExperienceController?>()!;

    return AuraSheet(
      title: getTranslated('motion_setting', context),
      child: Column(children: [
        // What is chosen is seen at once: AURA's rings come together the way everything will move from now on.
        SizedBox(
          height: 132,
          child: AuraFilmStrip(AuraFilm.ringsLink,
              key: ValueKey(motion.motionLevel), height: 132),
        ),
        const SizedBox(height: 14),
        for (final level in [null, ...ExperienceController.levels])
          AuraChoice(
              title: MotionSettingsEntry.nameOf(context, level),
              isChosen: motion.motionLevel == level,
              onTap: () => motion.chooseMotion(level)),
      ]),
    );
  }
}
