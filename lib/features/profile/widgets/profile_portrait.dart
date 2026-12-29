import 'dart:io';

import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/page/aura_arch.dart';
import 'package:syriapharmacy/common/page/aura_bones.dart';
import 'package:syriapharmacy/common/page/aura_sheet.dart';
import 'package:syriapharmacy/features/media_guidance/media_guidance_widget.dart';
import 'package:syriapharmacy/features/profile/domain/models/profile_model.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';
import 'package:syriapharmacy/theme/experience/aura_stage.dart';
import 'package:syriapharmacy/theme/experience/aura_window.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

/// The portrait of the customer in its niche under the lamp, and the way to another one.
class ProfilePortrait extends StatelessWidget {
  const ProfilePortrait(
      {super.key, required this.user, this.chosen, required this.onChange});

  final ProfileModel user;

  /// Taken from the phone and not saved yet.
  final File? chosen;
  final VoidCallback onChange;

  static const Size _niche = Size(124, 154);

  String get _name => '${user.fName ?? ''} ${user.lName ?? ''}'.trim();

  @override
  Widget build(BuildContext context) => AuraStage(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 26),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        light: const StageLight(floor: .7, spread: .6),
        child: Builder(builder: (context) {
          final look = AuraLook.of(context);

          return Column(children: [
            Semantics(
              button: true,
              label: getTranslated('choose_from_gallery', context),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onChange,
                child: AuraWindow(
                  outline: const NicheOutline(),
                  child: SizedBox.fromSize(
                    size: _niche,
                    child: ColoredBox(
                      color: look.garden.strongFill,
                      child: chosen == null
                          ? AuraPictureOrLetter(
                              name: _name,
                              picture: user.imageFullUrl?.path,
                              fit: BoxFit.cover)
                          : Image.file(chosen!, fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(_name,
                textAlign: TextAlign.center,
                style: tajawalBlack.copyWith(
                    fontSize: 24, height: 1.3, color: look.palette.text)),
            const SizedBox(height: 10),
            AuraChip(getTranslated('choose_from_gallery', context)!,
                isOn: false,
                leading: Icon(Icons.photo_camera_outlined,
                    size: 18, color: look.garden.sandText),
                onTap: onChange),
            const SizedBox(height: 10),
            const MediaGuidanceWidget(
                of: 'person', textAlign: TextAlign.center),
          ]);
        }),
      );
}

/// The same shapes while the shop is asked who the customer is.
class ProfileBones extends StatelessWidget {
  const ProfileBones({super.key});

  @override
  Widget build(BuildContext context) => AuraBones(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const AuraBone(height: 286),
            const SizedBox(height: 30),
            AuraBone.line(16, share: .3),
            for (var field = 0; field < 4; field++) ...const [
              SizedBox(height: 14),
              AuraBone(height: 60),
            ],
          ]),
        ),
      );
}

/// Beside a number or an address: whether the customer has shown that it is theirs, and if not, the way to show it.
class ProfileProof extends StatelessWidget {
  const ProfileProof(
      {super.key,
      required this.isProved,
      required this.whenNot,
      required this.onProve});

  final bool isProved;

  /// A key of the language files, for a reader of the screen.
  final String whenNot;
  final VoidCallback onProve;

  @override
  Widget build(BuildContext context) {
    final garden = AuraLook.of(context).garden;
    if (isProved) {
      return Icon(Icons.verified_rounded,
          size: 22,
          color: garden.good,
          semanticLabel: getTranslated('verified', context));
    }

    return Semantics(
      hint: getTranslated(whenNot, context),
      child: TextButton(
        onPressed: onProve,
        style: TextButton.styleFrom(
            foregroundColor: garden.sandText,
            minimumSize: const Size(48, 48),
            textStyle: textBold.copyWith(fontSize: 14)),
        child: Text(getTranslated('prove_it', context)!),
      ),
    );
  }
}
