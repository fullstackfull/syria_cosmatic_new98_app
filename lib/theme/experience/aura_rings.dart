import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriapharmacy/theme/experience/aura_look.dart';
import 'package:syriapharmacy/theme/experience/aura_motion.dart';

/// A ring with a light that runs round it: the shop is at work on it.
///
/// It stands only where something is really being waited for. Where nothing may move the ring is
/// lit as a whole.
class AuraRings extends StatefulWidget {
  const AuraRings({super.key, this.width = 40, this.color, this.label});

  final double width;

  /// The light's colour; the rest of the ring is a shade of it.
  final Color? color;

  /// What a screen reader says is being waited for.
  final String? label;

  static const Duration _round = Duration(milliseconds: 1500);

  @override
  State<AuraRings> createState() => _AuraRingsState();
}

class _AuraRingsState extends State<AuraRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run =
      AnimationController(vsync: this, duration: AuraRings._round);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mayRun = AuraMotion.of(context).distance > 0;
    if (mayRun && !_run.isAnimating) _run.repeat();
    if (!mayRun) _run.stop();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: widget.label,
        liveRegion: widget.label != null,
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.square(widget.width),
            painter: _RingPainter(
              _run,
              color: widget.color ?? AuraLook.of(context).garden.sand,
              isLit: AuraMotion.of(context).distance == 0,
            ),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.run, {required this.color, required this.isLit})
      : super(repaint: run);

  final Animation<double> run;
  final Color color;
  final bool isLit;

  /// How much of the ring the light covers, and how thick its line is to its width.
  static const double _light = .24;
  static const double _thick = .08;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2, size.width * _thick);
    final ring = (Offset.zero & size).deflate(line.strokeWidth / 2);
    canvas.drawOval(
        ring, line..color = color.withValues(alpha: isLit ? .9 : .26));
    if (isLit) return;

    const round = math.pi * 2;
    canvas.drawArc(ring, (run.value - .25) * round, _light * round, false,
        line..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.isLit != isLit;
}
