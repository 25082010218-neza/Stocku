import "dart:math";
import "package:flutter/material.dart";
import "../../core/utils/stokku_formatters.dart";

/// Model data penjualan bulanan untuk grafik Line Chart.
class MonthlySalesData {
  const MonthlySalesData({
    required this.monthIndex,
    required this.shortMonth,
    required this.monthName,
    required this.totalSales,
    this.totalInvoices = 0,
  });

  final int monthIndex;
  final String shortMonth;
  final String monthName;
  final int totalSales;
  final int totalInvoices;
}

/// CustomPainter untuk Donut Chart status pembayaran faktur (Lunas, Belum Lunas, Kredit).
class InvoiceDonutPainter extends CustomPainter {
  InvoiceDonutPainter({
    required this.paidCount,
    required this.unpaidCount,
    required this.creditCount,
  });

  final int paidCount;
  final int unpaidCount;
  final int creditCount;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 14;
    const strokeWidth = 22.0;

    final total = paidCount + unpaidCount + creditCount;
    if (total == 0) {
      final emptyPaint = Paint()
        ..color = const Color(0xFFE2E8F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, emptyPaint);
      return;
    }

    Paint buildArcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    var startAngle = -pi / 2;

    void drawSegment(int count, Color color) {
      if (count <= 0) return;
      final sweepAngle = (count / total) * 2 * pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        buildArcPaint(color),
      );
      startAngle += sweepAngle;
    }

    drawSegment(paidCount, const Color(0xFF16A34A));
    drawSegment(unpaidCount, const Color(0xFFD97706));
    drawSegment(creditCount, const Color(0xFF2563EB));
  }

  @override
  bool shouldRepaint(covariant InvoiceDonutPainter oldDelegate) =>
      oldDelegate.paidCount != paidCount ||
      oldDelegate.unpaidCount != unpaidCount ||
      oldDelegate.creditCount != creditCount;
}

/// CustomPainter untuk Line Chart total penjualan bulanan (Januari hingga bulan terakhir).
class MonthlySalesLineChartPainter extends CustomPainter {
  MonthlySalesLineChartPainter({
    required this.salesData,
    this.selectedIndex,
  });

  final List<MonthlySalesData> salesData;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (salesData.isEmpty) return;

    const leftPadding = 75.0;
    const rightPadding = 24.0;
    const topPadding = 38.0;
    const bottomPadding = 36.0;

    final chartWidth = size.width - leftPadding - rightPadding;
    final chartHeight = size.height - topPadding - bottomPadding;

    if (chartWidth <= 0 || chartHeight <= 0) return;

    final maxDataSales = salesData.fold<int>(
      0,
      (maxVal, item) => item.totalSales > maxVal ? item.totalSales : maxVal,
    );
    final maxScale = maxDataSales > 0 ? (maxDataSales * 1.15).ceil() : 10000000;

    // 1. Garis Kisi Horizontal & Label Sumbu Y
    const gridLineCount = 5;
    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;

    const textStyleY = TextStyle(
      color: Color(0xFF94A3B8),
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );

    for (int i = 0; i <= gridLineCount; i++) {
      final yRatio = i / gridLineCount;
      final y = topPadding + chartHeight * (1.0 - yRatio);
      final value = (maxScale * yRatio).round();

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: StokkuFormatters.formatCompactRupiah(value),
          style: textStyleY,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(leftPadding - tp.width - 10, y - tp.height / 2));
    }

    // 2. Titik Koordinat Garis (X & Y)
    final points = <Offset>[];
    final stepX =
        salesData.length > 1 ? chartWidth / (salesData.length - 1) : chartWidth;

    for (int i = 0; i < salesData.length; i++) {
      final x = leftPadding + i * stepX;
      final normalizedY = (salesData[i].totalSales / maxScale).clamp(0.0, 1.0);
      final y = topPadding + chartHeight * (1.0 - normalizedY);
      points.add(Offset(x, y));
    }

    // 3. Area Gradien Biru di Bawah Garis
    final fillPath = Path()..moveTo(points.first.dx, topPadding + chartHeight);
    for (int i = 0; i < points.length; i++) {
      if (i == 0) {
        fillPath.lineTo(points[i].dx, points[i].dy);
      } else {
        final p0 = points[i - 1];
        final p1 = points[i];
        final midX = (p0.dx + p1.dx) / 2;
        fillPath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }
    }
    fillPath.lineTo(points.last.dx, topPadding + chartHeight);
    fillPath.close();

    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF2563EB).withValues(alpha: 0.24),
        const Color(0xFF2563EB).withValues(alpha: 0.01),
      ],
    ).createShader(
      Rect.fromLTWH(leftPadding, topPadding, chartWidth, chartHeight),
    );

    canvas.drawPath(fillPath, Paint()..shader = fillGradient);

    // 4. Garis Kurva Halus (Line Chart)
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final p0 = points[i - 1];
      final p1 = points[i];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final strokePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, strokePaint);

    // 5. Titik Node, Badge Nilai Penjualan, & Label Bulan Sumbu X
    final dotOuterPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final dotBorderPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final dotCenterPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;

    const textStyleX = TextStyle(
      color: Color(0xFF475569),
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );
    const textStyleValue = TextStyle(
      color: Color(0xFF1E293B),
      fontSize: 10,
      fontWeight: FontWeight.bold,
    );

    final useFullName = (chartWidth / salesData.length) >= 60;

    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final item = salesData[i];
      final isSelected = selectedIndex == i;

      if (isSelected) {
        final selectGuidePaint = Paint()
          ..color = const Color(0xFF2563EB).withValues(alpha: 0.3)
          ..strokeWidth = 1.5;
        canvas.drawLine(
          Offset(p.dx, topPadding),
          Offset(p.dx, topPadding + chartHeight),
          selectGuidePaint,
        );
      }

      canvas.drawCircle(p, isSelected ? 7.5 : 5.0, dotOuterPaint);
      canvas.drawCircle(p, isSelected ? 7.5 : 5.0, dotBorderPaint);
      canvas.drawCircle(p, isSelected ? 3.5 : 2.5, dotCenterPaint);

      final valStr = StokkuFormatters.formatCompactRupiah(item.totalSales);
      final tpVal = TextPainter(
        text: TextSpan(text: valStr, style: textStyleValue),
        textDirection: TextDirection.ltr,
      )..layout();

      final valRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(p.dx, p.dy - 16),
          width: tpVal.width + 10,
          height: tpVal.height + 4,
        ),
        const Radius.circular(5),
      );
      canvas.drawRRect(
        valRect,
        Paint()
          ..color =
              isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        valRect,
        Paint()
          ..color =
              isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      tpVal.paint(
        canvas,
        Offset(p.dx - tpVal.width / 2, p.dy - 16 - tpVal.height / 2),
      );

      final labelText = useFullName ? item.monthName : item.shortMonth;
      final tpX = TextPainter(
        text: TextSpan(
          text: labelText,
          style: isSelected
              ? textStyleX.copyWith(
                  color: const Color(0xFF2563EB),
                  fontWeight: FontWeight.bold,
                )
              : textStyleX,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tpX.paint(
        canvas,
        Offset(p.dx - tpX.width / 2, topPadding + chartHeight + 10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant MonthlySalesLineChartPainter oldDelegate) =>
      oldDelegate.salesData != salesData ||
      oldDelegate.selectedIndex != selectedIndex;
}
