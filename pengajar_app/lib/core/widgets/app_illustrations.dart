import 'dart:math' as math;
import 'package:flutter/material.dart';

class GraduationCapIllustration extends StatelessWidget {
  final double size;

  const GraduationCapIllustration({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GraduationCapPainter(),
      ),
    );
  }
}

class _GraduationCapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cap base / skullcap (lower curve)
    final basePaint = Paint()
      ..color = const Color(0xFF1E272E)
      ..style = PaintingStyle.fill;

    final basePath = Path();
    basePath.moveTo(w * 0.32, h * 0.52);
    basePath.lineTo(w * 0.32, h * 0.70);
    basePath.quadraticBezierTo(w * 0.50, h * 0.84, w * 0.68, h * 0.70);
    basePath.lineTo(w * 0.68, h * 0.52);
    basePath.close();
    canvas.drawPath(basePath, basePaint);

    // Diamond cap top (mortarboard)
    final diamondPaint = Paint()
      ..color = const Color(0xFF2F3542)
      ..style = PaintingStyle.fill;

    final diamondPath = Path();
    diamondPath.moveTo(w * 0.50, h * 0.28); // top
    diamondPath.lineTo(w * 0.88, h * 0.46); // right
    diamondPath.lineTo(w * 0.50, h * 0.62); // bottom
    diamondPath.lineTo(w * 0.12, h * 0.46); // left
    diamondPath.close();

    // Subtle 3D edge under diamond
    final edgePaint = Paint()
      ..color = const Color(0xFF1E272E)
      ..style = PaintingStyle.fill;
    final edgePath = Path();
    edgePath.moveTo(w * 0.12, h * 0.46);
    edgePath.lineTo(w * 0.50, h * 0.62);
    edgePath.lineTo(w * 0.88, h * 0.46);
    edgePath.lineTo(w * 0.88, h * 0.49);
    edgePath.lineTo(w * 0.50, h * 0.65);
    edgePath.lineTo(w * 0.12, h * 0.49);
    edgePath.close();
    canvas.drawPath(edgePath, edgePaint);

    canvas.drawPath(diamondPath, diamondPaint);

    // Center button
    final buttonPaint = Paint()
      ..color = const Color(0xFFF1C40F)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.45), w * 0.045, buttonPaint);

    // Golden Tassel (hanging to the right)
    final tasselPaint = Paint()
      ..color = const Color(0xFFF39C12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round;

    final tasselPath = Path();
    tasselPath.moveTo(w * 0.50, h * 0.45);
    tasselPath.quadraticBezierTo(w * 0.68, h * 0.48, w * 0.76, h * 0.62);
    canvas.drawPath(tasselPath, tasselPaint);

    // Tassel skirt / brush
    final skirtPaint = Paint()
      ..color = const Color(0xFFF1C40F)
      ..style = PaintingStyle.fill;
    final skirtPath = Path();
    skirtPath.moveTo(w * 0.74, h * 0.62);
    skirtPath.lineTo(w * 0.82, h * 0.76);
    skirtPath.lineTo(w * 0.70, h * 0.76);
    skirtPath.close();
    canvas.drawPath(skirtPath, skirtPaint);

    // Tassel ring
    final ringPaint = Paint()
      ..color = const Color(0xFFD35400)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.75, h * 0.63), w * 0.03, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class BriefcaseIllustration extends StatelessWidget {
  final double size;

  const BriefcaseIllustration({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BriefcasePainter(),
      ),
    );
  }
}

class _BriefcasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Handle
    final handlePaint = Paint()
      ..color = const Color(0xFF57606F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round;

    final handlePath = Path();
    handlePath.moveTo(w * 0.38, h * 0.34);
    handlePath.quadraticBezierTo(w * 0.38, h * 0.22, w * 0.50, h * 0.22);
    handlePath.quadraticBezierTo(w * 0.62, h * 0.22, w * 0.62, h * 0.34);
    canvas.drawPath(handlePath, handlePaint);

    // Bag body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.32, w * 0.68, h * 0.48),
      Radius.circular(w * 0.10),
    );
    final bodyPaint = Paint()
      ..color = const Color(0xFF8B572A)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(bodyRect, bodyPaint);

    // Top Flap
    final flapRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.32, w * 0.68, h * 0.24),
      Radius.circular(w * 0.08),
    );
    final flapPaint = Paint()
      ..color = const Color(0xFFA06634)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(flapRect, flapPaint);

    // Straps
    final strapPaint = Paint()
      ..color = const Color(0xFF6B4019)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.32, w * 0.07, h * 0.48),
        Radius.circular(w * 0.02),
      ),
      strapPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.65, h * 0.32, w * 0.07, h * 0.48),
        Radius.circular(w * 0.02),
      ),
      strapPaint,
    );

    // Golden lock / clasp
    final lockPaint = Paint()
      ..color = const Color(0xFFF1C40F)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.45, h * 0.48, w * 0.10, h * 0.12),
        Radius.circular(w * 0.02),
      ),
      lockPaint,
    );

    final lockHole = Paint()
      ..color = const Color(0xFF2C3E50)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.54), w * 0.02, lockHole);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class GoldenStarIllustration extends StatelessWidget {
  final double size;

  const GoldenStarIllustration({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoldenStarPainter(),
      ),
    );
  }
}

class _GoldenStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Outer glow / sparkles
    final sparkPaint = Paint()
      ..color = const Color(0xFFFFEAA7).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(w * 0.82, h * 0.24), w * 0.04, sparkPaint);
    canvas.drawCircle(Offset(w * 0.18, h * 0.30), w * 0.03, sparkPaint);
    canvas.drawCircle(Offset(w * 0.85, h * 0.72), w * 0.035, sparkPaint);

    // 5 pointed star
    final starPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFE066), Color(0xFFF39C12)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final path = Path();
    final outerR = w * 0.38;
    final innerR = w * 0.17;
    const points = 5;
    final angle = math.pi / points;

    for (int i = 0; i < 2 * points; i++) {
      final r = (i % 2 == 0) ? outerR : innerR;
      final currAngle = i * angle - math.pi / 2;
      final x = cx + r * math.cos(currAngle);
      final y = cy + r * math.sin(currAngle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Shadow
    canvas.drawShadow(path, const Color(0xFFE67E22), 6, true);
    canvas.drawPath(path, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class BarChartIllustration extends StatelessWidget {
  final double size;

  const BarChartIllustration({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BarChartPainter(),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(w * 0.15, h * 0.25), Offset(w * 0.85, h * 0.25), gridPaint);
    canvas.drawLine(Offset(w * 0.15, h * 0.52), Offset(w * 0.85, h * 0.52), gridPaint);

    // Baseline
    final basePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.12, h * 0.80), Offset(w * 0.88, h * 0.80), basePaint);

    // Bar 1: Blue (left)
    final bar1Rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.44, w * 0.12, h * 0.36),
      Radius.circular(w * 0.02),
    );
    final bar1Paint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(bar1Rect, bar1Paint);

    // Bar 2: Red (center)
    final bar2Rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.44, h * 0.22, w * 0.12, h * 0.58),
      Radius.circular(w * 0.02),
    );
    final bar2Paint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(bar2Rect, bar2Paint);

    // Bar 3: Green (right)
    final bar3Rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.64, h * 0.34, w * 0.12, h * 0.46),
      Radius.circular(w * 0.02),
    );
    final bar3Paint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(bar3Rect, bar3Paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class MoneyBagIllustration extends StatelessWidget {
  final double size;

  const MoneyBagIllustration({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MoneyBagPainter(),
      ),
    );
  }
}

class _MoneyBagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Golden Sack Body
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF6D365), Color(0xFFFDA085)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Sack body path
    final sackPath = Path();
    sackPath.moveTo(w * 0.42, h * 0.36);
    sackPath.quadraticBezierTo(w * 0.16, h * 0.46, w * 0.20, h * 0.72);
    sackPath.quadraticBezierTo(w * 0.24, h * 0.88, w * 0.50, h * 0.88);
    sackPath.quadraticBezierTo(w * 0.76, h * 0.88, w * 0.80, h * 0.72);
    sackPath.quadraticBezierTo(w * 0.84, h * 0.46, w * 0.58, h * 0.36);
    sackPath.close();

    canvas.drawShadow(sackPath, const Color(0xFFE67E22), 4, false);
    canvas.drawPath(sackPath, bodyPaint);

    // Ruffled top of bag
    final topPath = Path();
    topPath.moveTo(w * 0.38, h * 0.34);
    topPath.lineTo(w * 0.32, h * 0.22);
    topPath.quadraticBezierTo(w * 0.42, h * 0.26, w * 0.50, h * 0.20);
    topPath.quadraticBezierTo(w * 0.58, h * 0.26, w * 0.68, h * 0.22);
    topPath.lineTo(w * 0.62, h * 0.34);
    topPath.close();

    final topPaint = Paint()
      ..color = const Color(0xFFF6D365)
      ..style = PaintingStyle.fill;
    canvas.drawPath(topPath, topPaint);

    // Tie / rope around neck
    final ropePaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05
      ..strokeCap = StrokeCap.round;

    final ropePath = Path();
    ropePath.moveTo(w * 0.38, h * 0.36);
    ropePath.quadraticBezierTo(w * 0.50, h * 0.40, w * 0.62, h * 0.36);
    canvas.drawPath(ropePath, ropePaint);

    // Tied ends
    canvas.drawLine(Offset(w * 0.50, h * 0.38), Offset(w * 0.45, h * 0.46), ropePaint);
    canvas.drawLine(Offset(w * 0.50, h * 0.38), Offset(w * 0.55, h * 0.45), ropePaint);

    // Dollar sign '$'
    final textPainter = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: const Color(0xFF78350F),
          fontSize: w * 0.32,
          fontWeight: FontWeight.w900,
          fontFamily: 'sans-serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((w - textPainter.width) / 2, h * 0.54 - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class GoldenKeyIllustration extends StatelessWidget {
  final double size;

  const GoldenKeyIllustration({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoldenKeyPainter(),
      ),
    );
  }
}

class _GoldenKeyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    // Rotate key slightly for 3D perspective
    canvas.translate(w * 0.5, h * 0.5);
    canvas.rotate(-math.pi / 4);
    canvas.translate(-w * 0.5, -h * 0.5);

    final goldGradient = const LinearGradient(
      colors: [Color(0xFFFFDF6D), Color(0xFFE67E22)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final keyPaint = Paint()
      ..shader = goldGradient
      ..style = PaintingStyle.fill;

    // Bow (circular head of key)
    final bowCenter = Offset(w * 0.35, h * 0.50);
    final bowRadius = w * 0.22;
    canvas.drawCircle(bowCenter, bowRadius, keyPaint);

    // Inner hole in bow
    final holePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(bowCenter, bowRadius * 0.45, holePaint);

    // Shaft of the key
    final shaftRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.50, h * 0.44, w * 0.40, h * 0.12),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(shaftRect, keyPaint);

    // Teeth of the key
    final tooth1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.74, h * 0.54, w * 0.09, h * 0.16),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(tooth1, keyPaint);

    final tooth2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.85, h * 0.54, w * 0.08, h * 0.20),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(tooth2, keyPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class EnvelopeIllustration extends StatelessWidget {
  final double size;

  const EnvelopeIllustration({super.key, this.size = 70});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _EnvelopePainter(),
      ),
    );
  }
}

class _EnvelopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Envelope body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.28, w * 0.76, h * 0.52),
      Radius.circular(w * 0.08),
    );

    // Shadow
    canvas.drawRRect(
      bodyRect.shift(Offset(0, h * 0.04)),
      Paint()..color = const Color(0xFF5B43EA).withValues(alpha: 0.15),
    );

    // White/ivory envelope
    final envPaint = Paint()
      ..color = const Color(0xFFF8FAFC)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(bodyRect, envPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(bodyRect, borderPaint);

    // Letter paper poking out
    final paperRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.16, w * 0.56, h * 0.36),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(paperRect, Paint()..color = Colors.white);
    canvas.drawRRect(paperRect, borderPaint);

    // Blue & red stripes on letter
    final linePaint = Paint()
      ..color = const Color(0xFF5B43EA).withValues(alpha: 0.4)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(w * 0.28, h * 0.22), Offset(w * 0.65, h * 0.22), linePaint);
    canvas.drawLine(Offset(w * 0.28, h * 0.28), Offset(w * 0.55, h * 0.28), linePaint);

    // V-flap front
    final flapPath = Path();
    flapPath.moveTo(w * 0.12, h * 0.28);
    flapPath.lineTo(w * 0.50, h * 0.58);
    flapPath.lineTo(w * 0.88, h * 0.28);
    final flapPaint = Paint()
      ..color = const Color(0xFFEDF2F7)
      ..style = PaintingStyle.fill;
    canvas.drawPath(flapPath, flapPaint);
    canvas.drawPath(flapPath, borderPaint);

    // Lower V lines
    final foldPath = Path();
    foldPath.moveTo(w * 0.12, h * 0.80);
    foldPath.lineTo(w * 0.42, h * 0.52);
    foldPath.moveTo(w * 0.88, h * 0.80);
    foldPath.lineTo(w * 0.58, h * 0.52);
    canvas.drawPath(foldPath, borderPaint);

    // Purple Seal Badge
    final sealPaint = Paint()
      ..color = const Color(0xFF5B43EA)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.58), w * 0.09, sealPaint);

    final innerSeal = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.58), w * 0.04, innerSeal);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class SuccessCheckmarkIllustration extends StatelessWidget {
  final double size;

  const SuccessCheckmarkIllustration({super.key, this.size = 110});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F8EE),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00B894).withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: size * 0.56,
              height: size * 0.56,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF00C896), Color(0xFF009668)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: size * 0.36,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GoldenBellIllustration extends StatelessWidget {
  final double size;

  const GoldenBellIllustration({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoldenBellPainter(),
      ),
    );
  }
}

class _GoldenBellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Golden gradient
    final goldGradient = const LinearGradient(
      colors: [Color(0xFFFFDF6D), Color(0xFFF39C12)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final bellPaint = Paint()
      ..shader = goldGradient
      ..style = PaintingStyle.fill;

    // Bell body path
    final bellPath = Path();
    bellPath.moveTo(w * 0.44, h * 0.18);
    // top ring/handle
    bellPath.quadraticBezierTo(w * 0.50, h * 0.10, w * 0.56, h * 0.18);
    // upper curve
    bellPath.quadraticBezierTo(w * 0.52, h * 0.35, w * 0.68, h * 0.62);
    // flare rim
    bellPath.quadraticBezierTo(w * 0.78, h * 0.76, w * 0.82, h * 0.82);
    // bottom edge
    bellPath.lineTo(w * 0.18, h * 0.82);
    bellPath.quadraticBezierTo(w * 0.22, h * 0.76, w * 0.32, h * 0.62);
    bellPath.quadraticBezierTo(w * 0.48, h * 0.35, w * 0.44, h * 0.18);
    bellPath.close();

    // Shadow
    canvas.drawShadow(bellPath, const Color(0xFFD35400), 3, false);
    canvas.drawPath(bellPath, bellPaint);

    // Rim bar
    final rimRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.15, h * 0.80, w * 0.70, h * 0.08),
      Radius.circular(w * 0.04),
    );
    final rimPaint = Paint()
      ..color = const Color(0xFFD68910)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rimRect, rimPaint);

    // Clapper at bottom
    final clapperPaint = Paint()
      ..color = const Color(0xFFB9770E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.90), w * 0.08, clapperPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class PartyPopperIllustration extends StatelessWidget {
  final double size;

  const PartyPopperIllustration({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PartyPopperPainter(),
      ),
    );
  }
}

class _PartyPopperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Party Popper Cone (Gold & Orange)
    final conePath = Path();
    conePath.moveTo(w * 0.22, h * 0.82); // tip bottom-left
    conePath.lineTo(w * 0.58, h * 0.38); // top-left rim
    conePath.quadraticBezierTo(w * 0.72, h * 0.46, w * 0.64, h * 0.62); // rim curve
    conePath.close();

    final conePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFB300), Color(0xFFFF8F00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    canvas.drawPath(conePath, conePaint);

    // Red stripes on cone
    final stripePaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.32, h * 0.68), Offset(w * 0.44, h * 0.60), stripePaint);
    canvas.drawLine(Offset(w * 0.42, h * 0.56), Offset(w * 0.54, h * 0.48), stripePaint);

    // Rim of the cone
    final rimPaint = Paint()
      ..color = const Color(0xFFFDE047)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.61, h * 0.50), width: w * 0.16, height: h * 0.26),
      rimPaint,
    );

    // Confetti particles exploding outward
    final p1 = Paint()..color = const Color(0xFF3B82F6); // blue
    final p2 = Paint()..color = const Color(0xFFEC4899); // pink
    final p3 = Paint()..color = const Color(0xFF10B981); // green
    final p4 = Paint()..color = const Color(0xFF8B5CF6); // purple
    final p5 = Paint()..color = const Color(0xFFF59E0B); // amber

    // Dots
    canvas.drawCircle(Offset(w * 0.72, h * 0.26), w * 0.04, p1);
    canvas.drawCircle(Offset(w * 0.85, h * 0.36), w * 0.035, p2);
    canvas.drawCircle(Offset(w * 0.58, h * 0.22), w * 0.04, p3);
    canvas.drawCircle(Offset(w * 0.44, h * 0.26), w * 0.03, p4);
    canvas.drawCircle(Offset(w * 0.80, h * 0.52), w * 0.035, p5);

    // Streamers / ribbons
    final ribbonPaint1 = Paint()
      ..color = const Color(0xFFEC4899)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final rib1 = Path();
    rib1.moveTo(w * 0.68, h * 0.38);
    rib1.quadraticBezierTo(w * 0.76, h * 0.30, w * 0.74, h * 0.18);
    rib1.quadraticBezierTo(w * 0.72, h * 0.10, w * 0.80, h * 0.12);
    canvas.drawPath(rib1, ribbonPaint1);

    final ribbonPaint2 = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final rib2 = Path();
    rib2.moveTo(w * 0.60, h * 0.42);
    rib2.quadraticBezierTo(w * 0.50, h * 0.32, w * 0.48, h * 0.20);
    rib2.quadraticBezierTo(w * 0.46, h * 0.12, w * 0.54, h * 0.14);
    canvas.drawPath(rib2, ribbonPaint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class TrashBinIllustration extends StatelessWidget {
  final double size;

  const TrashBinIllustration({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TrashBinPainter(),
      ),
    );
  }
}

class _TrashBinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Crumpled paper inside peeking out
    final paperPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.fill;
    final paperShadow = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.fill;

    final paperPath = Path();
    paperPath.moveTo(w * 0.35, h * 0.28);
    paperPath.lineTo(w * 0.45, h * 0.18);
    paperPath.lineTo(w * 0.58, h * 0.20);
    paperPath.lineTo(w * 0.65, h * 0.30);
    paperPath.lineTo(w * 0.50, h * 0.35);
    paperPath.close();
    canvas.drawPath(paperPath, paperPaint);

    final paperFold = Path();
    paperFold.moveTo(w * 0.45, h * 0.18);
    paperFold.lineTo(w * 0.52, h * 0.28);
    paperFold.lineTo(w * 0.40, h * 0.26);
    paperFold.close();
    canvas.drawPath(paperFold, paperShadow);

    // Bin wire color
    final wirePaint = Paint()
      ..color = const Color(0xFF64748B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final wireThinPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    // Outer contour path of the bin (tapered trapezoid with curved bottom)
    final binPath = Path();
    binPath.moveTo(w * 0.22, h * 0.28);
    binPath.lineTo(w * 0.30, h * 0.85);
    binPath.quadraticBezierTo(w * 0.50, h * 0.90, w * 0.70, h * 0.85);
    binPath.lineTo(w * 0.78, h * 0.28);

    // Draw vertical mesh ribs
    final ribCount = 7;
    for (int i = 0; i <= ribCount; i++) {
      final t = i / ribCount;
      final topX = (w * 0.22) + (w * 0.56) * t;
      final bottomX = (w * 0.30) + (w * 0.40) * t;
      final bottomY = h * 0.85 + math.sin(t * math.pi) * (h * 0.05);
      canvas.drawLine(
        Offset(topX, h * 0.28),
        Offset(bottomX, bottomY),
        wireThinPaint,
      );
    }

    // Horizontal bands
    final band1Y = h * 0.46;
    final b1Left = (w * 0.22) + ((w * 0.30) - (w * 0.22)) * 0.3;
    final b1Right = (w * 0.78) - ((w * 0.78) - (w * 0.70)) * 0.3;
    final b1Path = Path()
      ..moveTo(b1Left, band1Y)
      ..quadraticBezierTo(w * 0.50, band1Y + h * 0.04, b1Right, band1Y);
    canvas.drawPath(b1Path, wireThinPaint);

    final band2Y = h * 0.66;
    final b2Left = (w * 0.22) + ((w * 0.30) - (w * 0.22)) * 0.65;
    final b2Right = (w * 0.78) - ((w * 0.78) - (w * 0.70)) * 0.65;
    final b2Path = Path()
      ..moveTo(b2Left, band2Y)
      ..quadraticBezierTo(w * 0.50, band2Y + h * 0.035, b2Right, band2Y);
    canvas.drawPath(b2Path, wireThinPaint);

    // Draw outer bin contour
    canvas.drawPath(binPath, wirePaint);

    // Top Rim Ellipse
    final rimRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.28),
      width: w * 0.56,
      height: h * 0.14,
    );
    canvas.drawOval(rimRect, wirePaint);

    // Bottom Rim Ellipse
    final bottomRimRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.86),
      width: w * 0.40,
      height: h * 0.08,
    );
    canvas.drawOval(bottomRimRect, wirePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class FlyingMoneyIllustration extends StatelessWidget {
  final double size;

  const FlyingMoneyIllustration({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FlyingMoneyPainter(),
      ),
    );
  }
}

class _FlyingMoneyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Wing Paint
    final wingPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.fill;
    final wingOutline = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Left Wing
    final leftWing = Path();
    leftWing.moveTo(w * 0.35, h * 0.45);
    leftWing.quadraticBezierTo(w * 0.15, h * 0.25, w * 0.05, h * 0.35);
    leftWing.quadraticBezierTo(w * 0.12, h * 0.50, w * 0.10, h * 0.60);
    leftWing.quadraticBezierTo(w * 0.22, h * 0.58, w * 0.32, h * 0.55);
    leftWing.close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(leftWing, wingOutline);

    // Right Wing
    final rightWing = Path();
    rightWing.moveTo(w * 0.65, h * 0.45);
    rightWing.quadraticBezierTo(w * 0.85, h * 0.25, w * 0.95, h * 0.35);
    rightWing.quadraticBezierTo(w * 0.88, h * 0.50, w * 0.90, h * 0.60);
    rightWing.quadraticBezierTo(w * 0.78, h * 0.58, w * 0.68, h * 0.55);
    rightWing.close();
    canvas.drawPath(rightWing, wingPaint);
    canvas.drawPath(rightWing, wingOutline);

    // Banknote Stack Base (Bottom Note)
    final stackPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.fill;
    final btmRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.53), width: w * 0.48, height: h * 0.26),
      const Radius.circular(6),
    );
    canvas.drawRRect(btmRect, stackPaint);

    // Banknote (Top Note)
    final notePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.fill;
    final noteOutline = Paint()
      ..color = const Color(0xFF047857)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final noteRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.48), width: w * 0.48, height: h * 0.26),
      const Radius.circular(6),
    );
    canvas.drawRRect(noteRect, notePaint);
    canvas.drawRRect(noteRect, noteOutline);

    // Currency Oval in Center of Note
    final centerOval = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.48), width: w * 0.22, height: h * 0.16),
      centerOval,
    );

    // Dollar / Currency Symbol
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Rp',
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(w * 0.50 - (textPainter.width / 2), h * 0.48 - (textPainter.height / 2)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CreditCardIllustration extends StatelessWidget {
  final double size;

  const CreditCardIllustration({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CreditCardPainter(),
      ),
    );
  }
}

class _CreditCardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Card dimensions
    final cardW = w * 0.88;
    final cardH = h * 0.56;
    final left = (w - cardW) / 2;
    final top = (h - cardH) / 2;

    // Subtle 3D shadow or bottom card edge
    final shadowPaint = Paint()
      ..color = const Color(0xFFD97706).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final shadowRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top + 3, cardW, cardH),
      const Radius.circular(8),
    );
    canvas.drawRRect(shadowRRect, shadowPaint);

    // Card body (Gold / Amber / Beige gradient)
    final cardPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A), Color(0xFFF59E0B)],
      ).createShader(Rect.fromLTWH(left, top, cardW, cardH));

    final cardRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, cardW, cardH),
      const Radius.circular(8),
    );
    canvas.drawRRect(cardRRect, cardPaint);

    // Card border
    final borderPaint = Paint()
      ..color = const Color(0xFFD97706)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawRRect(cardRRect, borderPaint);

    // Magnetic strip / dark band across top
    final stripPaint = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top + cardH * 0.16, cardW, cardH * 0.22),
        topLeft: Radius.zero,
        topRight: Radius.zero,
      ),
      stripPaint,
    );

    // Chip (metallic gold rectangle on left)
    final chipPaint = Paint()
      ..color = const Color(0xFFFEF08A)
      ..style = PaintingStyle.fill;
    final chipOutline = Paint()
      ..color = const Color(0xFFB45309)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final chipRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left + cardW * 0.10, top + cardH * 0.50, cardW * 0.18, cardH * 0.26),
      const Radius.circular(3),
    );
    canvas.drawRRect(chipRRect, chipPaint);
    canvas.drawRRect(chipRRect, chipOutline);

    // Embossed number placeholder (dashes/dots)
    final dotPaint = Paint()
      ..color = const Color(0xFF78350F).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left + cardW * 0.36 + (i * cardW * 0.14), top + cardH * 0.58, cardW * 0.09, cardH * 0.09),
          const Radius.circular(1.5),
        ),
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}



