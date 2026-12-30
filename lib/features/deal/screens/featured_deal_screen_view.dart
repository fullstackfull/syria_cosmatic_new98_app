import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/common/page/aura_bones.dart';
import 'package:syriapharmacy/common/page/aura_if_reached.dart';
import 'package:syriapharmacy/common/page/aura_page.dart';
import 'package:syriapharmacy/common/page/aura_product_list.dart';
import 'package:syriapharmacy/features/deal/controllers/featured_deal_controller.dart';
import 'package:syriapharmacy/features/deal/widgets/one_in_the_light.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_outline.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';

/// What the shop chose to show: one thing after the other in the light of its window.
class FeaturedDealScreenView extends StatelessWidget {
  const FeaturedDealScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final deals = context.watch<FeaturedDealController>();
    final products = deals.featuredDealProductList;

    return AuraPage(
      screen: 'shop-offers',
      title: getTranslated('featured_deals', context)!,
      onRefresh: deals.getFeaturedDealList,
      slivers: [
        if (products == null)
          const SliverToBoxAdapter(child: AuraIfReached(child: _Bones()))
        else if (products.isEmpty)
          AuraProductList(
            products: products,
            nothing: 'currently_no_offers_available',
            scene: AuraScene.megaphone,
          )
        else
          SliverToBoxAdapter(
            child: OneInTheLight(products: products, place: 'featured-deal'),
          ),
      ],
    );
  }
}

class _Bones extends StatelessWidget {
  const _Bones();

  @override
  Widget build(BuildContext context) => const AuraBones(
        child: Column(children: [
          FractionallySizedBox(
            widthFactor: .68,
            child: AspectRatio(
              aspectRatio: .74,
              child: AuraBone(outline: NicheOutline()),
            ),
          ),
          SizedBox(height: 34),
          AuraBone(width: 190, height: 18),
          SizedBox(height: 14),
          AuraBone(width: 120, height: 26),
        ]),
      );
}
