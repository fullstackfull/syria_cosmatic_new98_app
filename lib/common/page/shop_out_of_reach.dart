import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:syriapharmacy/common/basewidget/custom_button_widget.dart';
import 'package:syriapharmacy/common/page/aura_notice.dart';
import 'package:syriapharmacy/helper/connection.dart';
import 'package:syriapharmacy/helper/route_healper.dart';
import 'package:syriapharmacy/localization/language_constrants.dart';
import 'package:syriapharmacy/theme/experience/aura_scene.dart';
import 'package:syriapharmacy/theme/experience/aura_shake.dart';

/// Stands in place of the shop while nothing of it can be shown yet: the telephone has no connection, or the shop does not answer.
class ShopOutOfReach extends StatefulWidget {
  const ShopOutOfReach({super.key, required this.hasConnection});

  /// Whether the telephone is connected, and only the shop is silent.
  final bool hasConnection;

  @override
  State<ShopOutOfReach> createState() => _ShopOutOfReachState();
}

class _ShopOutOfReachState extends State<ShopOutOfReach> {
  bool _isLooking = false;
  int _foundNone = 0;

  @override
  void initState() {
    super.initState();
    Connection.isBack.addListener(_connectionIsBack);
  }

  @override
  void dispose() {
    Connection.isBack.removeListener(_connectionIsBack);
    super.dispose();
  }

  void _connectionIsBack() {
    if (mounted && !_isLooking) _tryAgain();
  }

  Future<void> _tryAgain() async {
    setState(() => _isLooking = true);
    final found = await Connectivity().checkConnectivity();
    if (Connection.among(found)) {
      RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);
      return;
    }
    if (!mounted) return;
    setState(() {
      _isLooking = false;
      _foundNone++;
    });
  }

  @override
  Widget build(BuildContext context) => AuraNotice(
        object: AuraScene.candleOut,
        title: getTranslated(
            widget.hasConnection
                ? 'shop_does_not_answer'
                : 'no_internet_connection',
            context)!,
        note: getTranslated(_reason, context)!,
        foot: AuraShake(
          refusals: _foundNone,
          child: CustomButton(
              isLoading: _isLooking,
              buttonText: getTranslated('RETRY', context)!,
              onTap: _tryAgain),
        ),
      );

  String get _reason => _foundNone > 0
      ? 'still_no_connection'
      : widget.hasConnection
          ? 'try_again_in_a_while'
          : 'check_your_connection';
}
