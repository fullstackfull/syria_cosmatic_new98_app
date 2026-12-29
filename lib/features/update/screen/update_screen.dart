import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:syriapharmacy/common/basewidget/custom_button_widget.dart';
import 'package:syriapharmacy/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:syriapharmacy/common/page/aura_even_lines.dart';
import 'package:syriapharmacy/common/page/aura_page.dart';
import 'package:syriapharmacy/features/splash/controllers/splash_controller.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_brand.dart';
import 'package:syriapharmacy/theme/experience/aura_ground.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';
import 'package:syriapharmacy/theme/experience/aura_stage.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';
import 'package:syriapharmacy/utill/update_target.dart';

/// The app is too old for the shop: a new one waits in the window, and the way to it lies over the thumb.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  Future<void> _openTheStore(BuildContext context) async {
    final List<String> targets = UpdateTarget.candidates(
      control: Provider.of<SplashController>(context, listen: false)
          .configModel
          ?.userAppVersionControl,
      isIos: defaultTargetPlatform == TargetPlatform.iOS,
    );

    for (final String target in targets) {
      if (await canLaunchUrlString(target)) {
        await launchUrlString(target, mode: LaunchMode.externalApplication);
        return;
      }
    }

    if (context.mounted) {
      showCustomSnackBarWidget(
          getTranslated('open_the_store_yourself', context), context,
          snackBarType: SnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = AuraLook.of(context);
    final palette = look.palette;

    return Scaffold(
      backgroundColor: palette.background,
      bottomNavigationBar: AuraActionBar(
        child: CustomButton(
            buttonText: getTranslated('update_now', context)!,
            onTap: () => _openTheStore(context)),
      ),
      body: AuraGround(
        child: SizedBox.expand(
            child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, room) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(children: [
                AuraBrand.atTheHead(onDark: look.isDark),
                const SizedBox(height: 26),
                SizedBox(
                  width: 264,
                  height: (room.maxHeight -
                          250 -
                          AuraBrand.heightAtTheHead(onDark: look.isDark))
                      .clamp(210, 340)
                      .toDouble(),
                  child: const AuraStage(
                    outline: NicheOutline(foot: 28),
                    padding: EdgeInsets.fromLTRB(20, 60, 20, 10),
                    child: FittedBox(
                      alignment: Alignment.bottomCenter,
                      child: AuraStill(AuraScene.parcelOpen, size: 210),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Semantics(
                  header: true,
                  child: Text(getTranslated('new_version_ready', context)!,
                      textAlign: TextAlign.center,
                      style: tajawalBlack.copyWith(
                          fontSize: 27, height: 1.35, color: palette.text)),
                ),
                const SizedBox(height: 8),
                AuraEvenLines(Text(
                    getTranslated('your_app_is_deprecated', context)!,
                    textAlign: TextAlign.center,
                    style: textRegular.copyWith(
                        fontSize: 16, height: 1.65, color: palette.mutedText))),
              ]),
            ),
          ),
        )),
      ),
    );
  }
}
