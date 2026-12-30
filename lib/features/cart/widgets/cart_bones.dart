import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/page/aura_bones.dart';
import 'package:syriapharmacy/common/page/aura_page.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';

/// The basket on its way from the shop: a shop's head and its lines, in their places.
class CartBones extends StatelessWidget {
  const CartBones({super.key});

  @override
  Widget build(BuildContext context) => AuraBones(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AuraPage.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              AuraBone.line(16, share: .62),
              const SizedBox(height: 14),
              const AuraBone(height: 40),
              const SizedBox(height: 26),
              Row(children: [
                const AuraBone(width: 46, height: 46, outline: _round),
                const SizedBox(width: 14),
                Expanded(child: AuraBone.line(15, share: .5)),
              ]),
              const SizedBox(height: 22),
              for (var line = 0; line < 3; line++) const _LineBones(),
            ],
          ),
        ),
      );

  static const RoundOutline _round =
      RoundOutline(BorderRadius.all(Radius.circular(23)));
}

class _LineBones extends StatelessWidget {
  const _LineBones();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 26),
        child: Row(children: [
          const AuraBone(width: 84, height: 104, outline: NicheOutline()),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuraBone.line(14),
                const SizedBox(height: 9),
                AuraBone.line(12, share: .55),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: AuraBone.line(18, share: .6)),
                  const AuraBone(width: 120, height: 42),
                ]),
              ],
            ),
          ),
        ]),
      );
}
