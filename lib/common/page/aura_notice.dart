import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriapharmacy/theme/experience/garden_gate.dart';
import 'package:syriapharmacy/theme/experience/aura_brand.dart';
import 'package:syriapharmacy/theme/experience/aura_ground.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_night.dart';
import 'package:syriapharmacy/theme/experience/aura_pane.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

/// A page that stands in place of the whole shop: the garden at night with its gate shut, why it is shut, and what can be done meanwhile.
class AuraNotice extends StatelessWidget {
  const AuraNotice({
    super.key,
    required this.object,
    required this.title,
    required this.note,
    this.children = const [],
    this.foot,
  });

  /// What stands before the gate.
  final AuraScene object;
  final String title;
  final String note;
  final List<Widget> children;

  /// What can be done about it, over the thumb.
  final Widget? foot;

  @override
  Widget build(BuildContext context) {
    final night = AuraLook.of(context).night;
    final palette = night.palette;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light
          .copyWith(statusBarColor: Colors.transparent),
      child: AuraNight(
        child: AuraToTheEdge(
          color: PaneDecoration.stageOf(night).colors.last,
          child: Scaffold(
            backgroundColor: palette.background,
            body: Container(
              constraints: const BoxConstraints.expand(),
              decoration:
                  BoxDecoration(gradient: PaneDecoration.stageOf(night)),
              child: SafeArea(
                child: Column(children: [
                  Expanded(
                      child: LayoutBuilder(
                    builder: (context, room) => SingleChildScrollView(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 28),
                            const Center(
                                child: AuraBrand.atTheHead(onDark: true)),
                            SizedBox(
                                height: math.max(
                                    20,
                                    room.maxHeight * .5 -
                                        246 -
                                        AuraBrand.heightAtTheHead(
                                            onDark: true))),
                            GardenGate(object: object),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(24, 30, 24, 28),
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Semantics(
                                      header: true,
                                      child: Text(title,
                                          style: tajawalBlack.copyWith(
                                              fontSize: 28,
                                              height: 1.3,
                                              color: palette.text)),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(note,
                                        style: textRegular.copyWith(
                                            fontSize: 16,
                                            height: 1.65,
                                            color: night.garden.secondInk)),
                                    if (children.isNotEmpty)
                                      const SizedBox(height: 28),
                                    ...children,
                                  ]),
                            ),
                          ]),
                    ),
                  )),
                  if (foot case final foot?)
                    Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                        child: foot),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
