import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Decorative soft rolling hills landscape painter inspired by the reference design.
/// Paints tranquil layered curves in soft mint, sage, and pale teal.
class LandscapeBackdropPainter extends CustomPainter {
  final Color primaryTint;
  final Color secondaryTint;
  final Color accentTint;

  const LandscapeBackdropPainter({
    this.primaryTint = const Color(0xFFDCEFEB),
    this.secondaryTint = const Color(0xFFC7E6E0),
    this.accentTint = const Color(0xFFB0DDD4),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Background base fill
    final bgPaint = Paint()..color = AppColors.background;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), bgPaint);

    // Layer 1: Distant subtle mountain/hill
    final path1 = Path();
    path1.moveTo(0, height * 0.55);
    path1.cubicTo(
      width * 0.25,
      height * 0.35,
      width * 0.45,
      height * 0.65,
      width * 0.70,
      height * 0.40,
    );
    path1.quadraticBezierTo(width * 0.88, height * 0.28, width, height * 0.48);
    path1.lineTo(width, height);
    path1.lineTo(0, height);
    path1.close();

    final paint1 = Paint()
      ..color = primaryTint.withAlpha(140)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path1, paint1);

    // Layer 2: Mid-distance rolling ridge
    final path2 = Path();
    path2.moveTo(0, height * 0.70);
    path2.cubicTo(
      width * 0.20,
      height * 0.52,
      width * 0.55,
      height * 0.78,
      width * 0.80,
      height * 0.55,
    );
    path2.quadraticBezierTo(width * 0.92, height * 0.48, width, height * 0.62);
    path2.lineTo(width, height);
    path2.lineTo(0, height);
    path2.close();

    final paint2 = Paint()
      ..color = secondaryTint.withAlpha(160)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path2, paint2);

    // Layer 3: Foreground gentle crest
    final path3 = Path();
    path3.moveTo(0, height * 0.85);
    path3.cubicTo(
      width * 0.30,
      height * 0.72,
      width * 0.65,
      height * 0.88,
      width,
      height * 0.75,
    );
    path3.lineTo(width, height);
    path3.lineTo(0, height);
    path3.close();

    final paint3 = Paint()
      ..color = accentTint.withAlpha(180)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path3, paint3);
  }

  @override
  bool shouldRepaint(covariant LandscapeBackdropPainter oldDelegate) =>
      oldDelegate.primaryTint != primaryTint ||
      oldDelegate.secondaryTint != secondaryTint ||
      oldDelegate.accentTint != accentTint;
}

/// A widget providing the decorative landscape illustration background.
class LandscapeBackdrop extends StatelessWidget {
  final double height;
  final Widget? child;
  final Color? primaryTint;

  const LandscapeBackdrop({
    super.key,
    this.height = 160,
    this.child,
    this.primaryTint,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: LandscapeBackdropPainter(
          primaryTint: primaryTint ?? AppColors.softMint,
        ),
        child: child,
      ),
    );
  }
}
