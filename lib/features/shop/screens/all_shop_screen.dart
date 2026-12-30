import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriapharmacy/common/page/aura_empty.dart';
import 'package:syriapharmacy/common/page/aura_if_reached.dart';
import 'package:syriapharmacy/common/page/aura_page.dart';
import 'package:syriapharmacy/common/page/aura_parts.dart';
import 'package:syriapharmacy/common/page/aura_products.dart';
import 'package:syriapharmacy/common/page/aura_skeleton.dart';
import 'package:syriapharmacy/features/shop/controllers/shop_controller.dart';
import 'package:syriapharmacy/features/shop/widgets/seller_card.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';

/// The street of the shops: one front after the other, lit while it is open.
class AllTopSellerScreen extends StatefulWidget {
  final String title;
  const AllTopSellerScreen({super.key, required this.title});

  @override
  State<AllTopSellerScreen> createState() => _AllTopSellerScreenState();
}

class _AllTopSellerScreenState extends State<AllTopSellerScreen> {
  final ScrollController _scrolling = ScrollController();

  /// Which part of the marketplace is on the page: every shop, the best rated, or those that opened last.
  static const Map<String, String> _parts = {
    'all': 'all_vendors',
    'top': 'top_rated_vendors',
    'new': 'new_vendors',
  };

  @override
  void initState() {
    super.initState();
    context
        .read<ShopController>()
        .setSellerType(_parts.keys.first, notify: false);
  }

  @override
  void dispose() {
    _scrolling.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shops = context.watch<ShopController>();
    final model = shops.filteredSellerModel;
    final sellers = model?.sellers;

    return AuraPage(
      screen: 'shop-vendors',
      isNamedByItsHead: true,
      title: getTranslated(
              widget.title.isNotEmpty ? widget.title : 'our_vendors',
              context) ??
          getTranslated('our_vendors', context)!,
      controller: _scrolling,
      isEmpty: sellers?.isEmpty ?? false,
      slivers: [
        AuraPinned(
          height: 68,
          child: AuraSegments(
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            labels: [
              for (final words in _parts.values) getTranslated(words, context)!,
            ],
            index: _parts.keys.toList().indexOf(shops.sellerType),
            onSelect: (at) => shops.setSellerType(_parts.keys.elementAt(at)),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        if (sellers == null)
          const SliverToBoxAdapter(
              child:
                  AuraIfReached(child: AuraSkeleton(count: 3, height: 230)))
        else if (sellers.isEmpty)
          SliverToBoxAdapter(
            child: AuraEmpty(
                scene: AuraScene.door,
                title: getTranslated('no_shop_to_show', context)!),
          )
        else
          AuraPager(
            key: ValueKey(shops.sellerType),
            controller: _scrolling,
            totalSize: model!.totalSize,
            offset: model.offset,
            limit: model.limit,
            onPaginate: (offset) => shops.getFilteredSellerList(
                offset: offset, type: shops.sellerType),
            sliver: SliverList.builder(
              itemCount: sellers.length,
              itemBuilder: (context, index) => SellerCard(
                  sellerModel: sellers[index],
                  index: index,
                  length: sellers.length),
            ),
          ),
      ],
    );
  }
}
