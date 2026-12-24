import 'package:flutter/material.dart';

/// Renders an authentic North Indian Diamond-Style Lagna Kundli Chart
/// using Flutter's native Canvas (zero image/API overhead).
class NorthIndianChart extends StatelessWidget {
  final int ascendantSignNumber; // 1 = Aries ... 12 = Pisces
  final Map<int, List<String>> housePlanets;

  const NorthIndianChart({
    super.key,
    required this.ascendantSignNumber,
    required this.housePlanets,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD49A00), width: 2),
        ),
        child: CustomPaint(
          painter: _NorthIndianChartPainter(
            ascendantSignNumber: ascendantSignNumber,
            housePlanets: housePlanets,
          ),
        ),
      ),
    );
  }
}

class _NorthIndianChartPainter extends CustomPainter {
  final int ascendantSignNumber;
  final Map<int, List<String>> housePlanets;

  _NorthIndianChartPainter({
    required this.ascendantSignNumber,
    required this.housePlanets,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final linePaint = Paint()
      ..color = const Color(0xFFB8860B)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    // Outer square
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), linePaint);

    // Diagonals
    canvas.drawLine(const Offset(0, 0), Offset(w, h), linePaint);
    canvas.drawLine(Offset(w, 0), Offset(0, h), linePaint);

    // Inner Diamond
    final diamond = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w / 2, h)
      ..lineTo(0, h / 2)
      ..close();
    canvas.drawPath(diamond, linePaint);

    // Relative centers (dx, dy) for Houses 1 to 12 in North Indian Kundli layout
    final Map<int, Offset> houseCenters = {
      1: Offset(w * 0.50, h * 0.25),
      2: Offset(w * 0.25, h * 0.11),
      3: Offset(w * 0.11, h * 0.25),
      4: Offset(w * 0.25, h * 0.50),
      5: Offset(w * 0.11, h * 0.75),
      6: Offset(w * 0.25, h * 0.89),
      7: Offset(w * 0.50, h * 0.75),
      8: Offset(w * 0.75, h * 0.89),
      9: Offset(w * 0.89, h * 0.75),
      10: Offset(w * 0.75, h * 0.50),
      11: Offset(w * 0.89, h * 0.25),
      12: Offset(w * 0.75, h * 0.11),
    };

    for (int house = 1; house <= 12; house++) {
      final center = houseCenters[house]!;
      final signNum = ((ascendantSignNumber - 1 + house - 1) % 12) + 1;
      final planets = housePlanets[house] ?? [];

      // Sign number
      _drawText(
        canvas,
        '$signNum',
        Offset(center.dx, center.dy - 12),
        const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Color(0xFF8D6E63),
        ),
      );

      // Planets inside house
      final label = house == 1
          ? (planets.isEmpty ? 'Asc' : 'Asc ${planets.join(' ')}')
          : planets.join(' ');
      if (label.isNotEmpty) {
        _drawText(
          canvas,
          label,
          Offset(center.dx, center.dy + 6),
          const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        );
      }
    }
  }

  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 74);

    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _NorthIndianChartPainter oldDelegate) =>
      oldDelegate.ascendantSignNumber != ascendantSignNumber ||
      oldDelegate.housePlanets != housePlanets;
}
