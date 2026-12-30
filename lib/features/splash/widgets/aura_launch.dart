import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriapharmacy/features/splash/widgets/logo_place.dart';
import 'package:syriapharmacy/theme/aura_identity.dart';
import 'package:syriapharmacy/theme/experience/aura_brand.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';

/// The opening of the app: the whole logo of the shop on the ground its guide gives it, clear of everything. A soft light passes over it
/// once. When the page behind it is there, the ground lifts and the logo goes to where that page has it.
///
/// It takes over from the platform's own launch screen (`tool/generate_launch_assets.py`) on the same colour and at the same size, waits
/// for the app and never for itself: once the page is ready and the logo has been readable for a moment, it goes.
///
/// Without [appReady] it stays: that is the wait for the shop's settings, before there is any page
/// to open. The logo that has arrived there is standing already when the next one takes over.
class AuraLaunch extends StatefulWidget {
  const AuraLaunch({super.key, this.appReady, this.onFinished});

  final Future<void>? appReady;
  final VoidCallback? onFinished;

  static const Color ground = AuraIdentity.launchGround;
  static const Duration least = Duration(milliseconds: 600);

  /// The circle Android 12 shows of a logo on its launch screen, with some air within.
  static const double _circle = 180;

  /// What stands on the platform's own launch screen, and how large: what fits in that circle.
  static final StandingMark onThePlatform =
      AuraBrand.fittedInACircle(_circle, onDark: AuraIdentity.isLaunchDark);

  @override
  State<AuraLaunch> createState() => _AuraLaunchState();
}

class _AuraLaunchState extends State<AuraLaunch> with TickerProviderStateMixin {
  static const Duration _lifting = Duration(milliseconds: 320);
  static const Duration _goingToItsPlace = Duration(milliseconds: 620);

  late final AnimationController _arrival = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 950));
  late final AnimationController _leaving =
      AnimationController(vsync: this, duration: _lifting);

  static const Size _room = Size(216, 156);

  /// It is there at once, as large as the platform had it, and comes nearer.
  late final Animation<double> _nearing = CurvedAnimation(
      parent: _arrival,
      curve: const Interval(0, .5, curve: Curves.easeInOutCubic));
  Timer? _wait;
  bool _isReadable = false;
  bool _isReady = false;
  LogoPlaceState? _goal;

  static double _shown = 0;

  @override
  void initState() {
    super.initState();
    _arrival
      ..value = _shown
      ..addListener(() => _shown = _arrival.value);
    _leaving.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      _goal?.release();
      widget.onFinished?.call();
    });
    _wait = Timer(AuraLaunch.least, () {
      _isReadable = true;
      _leave();
    });
    _listen();
  }

  bool get _isStill => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isStill) {
      _arrival.value = 1;
    } else if (!_arrival.isCompleted && !_arrival.isAnimating) {
      _arrival.forward();
    }
  }

  Future<void> _listen() async {
    if (widget.appReady == null) return;
    await widget.appReady;
    if (!mounted) return;
    _isReady = true;
    _leave();
  }

  void _leave() {
    if (!_isReady || !_isReadable || !mounted) return;
    final goal = _isStill ? null : LogoPlace.now;
    if (goal != null) {
      setState(() => _goal = goal..hold());
      _leaving.duration = _goingToItsPlace;
    }
    _leaving.forward();
  }

  @override
  void dispose() {
    _wait?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) => _goal?.release());
    _arrival.dispose();
    _leaving.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasGoal = _goal != null;
    final ground = FadeTransition(
      opacity: ReverseAnimation(CurvedAnimation(
          parent: _leaving,
          curve: hasGoal
              ? const Interval(.1, .7, curve: Curves.easeInOut)
              : Curves.easeOut)),
      child: const ColoredBox(color: AuraLaunch.ground),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AuraIdentity.isLaunchDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Stack(fit: StackFit.expand, children: [
        ground,
        if (hasGoal)
          AnimatedBuilder(
            animation: _leaving,
            builder: (context, _) => _onItsWay(),
          )
        else
          FadeTransition(
            opacity: ReverseAnimation(
                CurvedAnimation(parent: _leaving, curve: Curves.easeOut)),
            child: Center(
              child: AnimatedBuilder(
                animation: _arrival,
                builder: (context, _) =>
                    _PassingLight(at: _arrival.value, child: _arriving()),
              ),
            ),
          ),
      ]),
    );
  }

  static final StandingMark _mark = AuraBrand.fitted(
      width: _room.width,
      height: _room.height,
      onDark: AuraIdentity.isLaunchDark);

  Widget get _logo => AuraBrand(
      width: _room.width,
      height: _room.height,
      onDark: AuraIdentity.isLaunchDark);

  /// From what the platform showed to what there is room for here. Where that was the sign alone, the whole logo comes out of it.
  Widget _arriving() {
    final before = AuraLaunch.onThePlatform;
    final isAnother = before.drawing != _mark.drawing && _nearing.value < 1;

    return SizedBox.fromSize(
      size: Size.lerp(before.size, _mark.size, _nearing.value),
      child: Stack(fit: StackFit.expand, children: [
        if (isAnother)
          Opacity(
            opacity: 1 - _nearing.value,
            child: FittedBox(
              child: AuraBrand(
                  height: before.size.height,
                  isMonogram: true,
                  onDark: AuraIdentity.isLaunchDark),
            ),
          ),
        Opacity(
            opacity: isAnother ? _nearing.value : 1,
            child: FittedBox(child: _logo)),
      ]),
    );
  }

  /// The logo between the middle of the screen and the place the page has for it, and from what it is here to what it is there.
  Widget _onItsWay() {
    final goal = _goal!;
    final from = Rect.fromCenter(
        center: MediaQuery.sizeOf(context).center(Offset.zero),
        width: _mark.size.width,
        height: _mark.size.height);
    final way = Curves.easeInOutCubic.transform(_leaving.value);
    final turned = const Interval(.36, .6).transform(way);

    return Stack(children: [
      Positioned.fromRect(
        rect: Rect.lerp(from, goal.where ?? from, way)!,
        child: Stack(fit: StackFit.expand, children: [
          Opacity(opacity: 1 - turned, child: FittedBox(child: _logo)),
          Opacity(opacity: turned, child: FittedBox(child: goal.widget.child)),
        ]),
      ),
    ]);
  }
}

/// A soft light that passes over the logo once, while [at] goes from 0 to 1. It lies on the letters themselves and nowhere else.
class _PassingLight extends StatelessWidget {
  const _PassingLight({required this.at, required this.child});

  final double at;
  final Widget child;

  static const double _begins = .35;

  /// Half as wide as the light, and how much it leans, in the measure of an [Alignment].
  static const double _half = .7;
  static const double _lean = .35;

  @override
  Widget build(BuildContext context) {
    final run = (at - _begins) / (1 - _begins);
    if (run <= 0 || run >= 1) return child;
    final middle = lerpDouble(-1 - _half, 1 + _half, run)!;
    final light = AuraLook.of(context).night.garden.sand;

    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (box) => LinearGradient(
        begin: AlignmentDirectional(middle - _half, -_lean),
        end: AlignmentDirectional(middle + _half, _lean),
        colors: [
          light.withValues(alpha: 0),
          light.withValues(alpha: .85),
          light.withValues(alpha: 0),
        ],
      ).createShader(box, textDirection: Directionality.of(context)),
      child: child,
    );
  }
}
