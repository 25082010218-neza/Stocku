import "package:flutter/material.dart";

/// Widget logo resmi aplikasi Stokku dengan fallback CustomPainter.
class StokkuLogo extends StatelessWidget {
  const StokkuLogo({super.key, this.size = 42, this.radius = 12});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          "assets/images/logo.png",
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => CustomPaint(
            size: Size(size, size),
            painter: _StokkuLogoPainter(),
          ),
        ),
      ),
    );
  }
}

class _StokkuLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Blue gradient background (squircle)
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0091FF), Color(0xFF0066FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final rrectBg = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(size.width * 0.24),
    );
    canvas.drawRRect(rrectBg, bgPaint);

    // 2. White inner window frame
    final strokeWidth = size.width * 0.075;
    final framePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final inset = size.width * 0.20;
    final frameRect = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    final innerRRect = RRect.fromRectAndRadius(
      frameRect,
      Radius.circular(size.width * 0.15),
    );
    canvas.drawRRect(innerRRect, framePaint);

    // 3. Horizontal divider line (header separator)
    final hY = frameRect.top + frameRect.height * 0.32;
    canvas.drawLine(
      Offset(frameRect.left, hY),
      Offset(frameRect.right, hY),
      framePaint,
    );

    // 4. Vertical divider line (sidebar separator)
    final vX = frameRect.left + frameRect.width * 0.36;
    canvas.drawLine(
      Offset(vX, hY),
      Offset(vX, frameRect.bottom),
      framePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
