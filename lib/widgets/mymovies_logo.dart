import 'package:flutter/material.dart';
import '../models/app_theme.dart';

class MyMoviesLogo extends StatelessWidget {
  final double iconSize;
  final bool showText;
  final double? textSize;
  final Axis direction;
  final bool withBackground;

  const MyMoviesLogo({
    super.key,
    this.iconSize = 96,
    this.showText = true,
    this.textSize,
    this.direction = Axis.vertical,
    this.withBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final icon = SizedBox(
      width: iconSize,
      height: iconSize,
      child: CustomPaint(painter: _ClapperboardPainter(withBackground)),
    );

    if (!showText) return icon;

    final text = Text(
      'MyMovies',
      style: TextStyle(
        color: AppTheme.accentColor,
        fontWeight: FontWeight.w800,
        fontSize: textSize ?? iconSize * 0.28,
        letterSpacing: 0.5,
      ),
    );

    if (direction == Axis.horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [icon, SizedBox(width: iconSize * 0.18), text],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [icon, SizedBox(height: iconSize * 0.12), text],
    );
  }
}

class _ClapperboardPainter extends CustomPainter {
  final bool withBackground;

  _ClapperboardPainter(this.withBackground);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    double sx(double x) => x / 500 * w;
    double sy(double y) => y / 500 * h;

    final bodyPaint = Paint()..color = AppTheme.surfaceHigh;
    final redPaint = Paint()..color = AppTheme.accentColor;

    if (withBackground) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, h),
          Radius.circular(w * 0.16),
        ),
        Paint()..color = AppTheme.cardColor,
      );
    }

    final barRect = Rect.fromLTRB(sx(108), sy(148), sx(368), sy(182));
    canvas.drawRect(barRect, bodyPaint);

    canvas.save();
    canvas.clipRect(barRect);
    for (final stripeStart in const [108.0, 168.0, 228.0, 288.0, 348.0]) {
      final stripe = Path()
        ..moveTo(sx(stripeStart), sy(182))
        ..lineTo(sx(stripeStart + 20), sy(182))
        ..lineTo(sx(stripeStart + 40), sy(148))
        ..lineTo(sx(stripeStart + 20), sy(148))
        ..close();
      canvas.drawPath(stripe, redPaint);
    }
    canvas.restore();

    canvas.drawRect(Rect.fromLTRB(sx(108), sy(182), sx(368), sy(322)), bodyPaint);

    for (final cy in const [212.0, 252.0, 292.0]) {
      canvas.drawCircle(Offset(sx(130), sy(cy)), sx(6), redPaint);
      canvas.drawCircle(Offset(sx(346), sy(cy)), sx(6), redPaint);
    }

    final playTriangle = Path()
      ..moveTo(sx(210), sy(222))
      ..lineTo(sx(210), sy(282))
      ..lineTo(sx(270), sy(252))
      ..close();
    canvas.drawPath(playTriangle, redPaint);
  }

  @override
  bool shouldRepaint(covariant _ClapperboardPainter oldDelegate) =>
      oldDelegate.withBackground != withBackground;
}
