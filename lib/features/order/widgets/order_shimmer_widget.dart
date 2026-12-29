import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/page/aura_bones.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';

/// The shelves of the orders while the shop has not answered.
class OrderShimmerWidget extends StatelessWidget {
  const OrderShimmerWidget({super.key});

  static const List<int> _things = [2, 3, 1, 2];

  @override
  Widget build(BuildContext context) => AuraBones(
        child: Column(children: [
          for (final things in _things)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    for (var at = 0; at < things; at++)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(end: 7),
                        child: AuraBone(
                            width: 56, height: 68, outline: NicheOutline()),
                      ),
                  ]),
                  const AuraBone(height: 4),
                  const SizedBox(height: 14),
                  AuraBone.line(16, share: .4),
                  const SizedBox(height: 8),
                  AuraBone.line(14, share: .55),
                ],
              ),
            ),
        ]),
      );
}
